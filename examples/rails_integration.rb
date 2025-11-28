# Rails Example: DNI Verification Service
# Place this in app/services/dni_verification_service.rb

class DniVerificationService
  def initialize(dni)
    @dni = dni
  end

  def call
    response = DniPeru.query(@dni)

    if response.success?
      {
        success: true,
        data: {
          dni: response.dni,
          nombres: response.nombres,
          apellido_paterno: response.apellido_paterno,
          apellido_materno: response.apellido_materno,
          nombre_completo: response.nombre_completo
        }
      }
    else
      { success: false, error: "DNI no encontrado" }
    end
  rescue DniPeru::InvalidDniError => e
    { success: false, error: "Formato de DNI inválido: #{e.message}" }
  rescue DniPeru::NotFoundError
    { success: false, error: "DNI no encontrado en RENIEC" }
  rescue DniPeru::UnauthorizedError => e
    Rails.logger.error "DniPeru API key error: #{e.message}"
    { success: false, error: "Error de configuración del servicio" }
  rescue DniPeru::RateLimitError => e
    Rails.logger.warn "DniPeru rate limit exceeded: #{e.message}"
    { success: false, error: "Servicio temporalmente no disponible. Intente más tarde." }
  rescue DniPeru::ConnectionError => e
    Rails.logger.error "DniPeru connection error: #{e.message}"
    { success: false, error: "Error de conexión con el servicio" }
  rescue DniPeru::ApiError => e
    Rails.logger.error "DniPeru API error: #{e.message}"
    { success: false, error: "Error en el servicio de verificación" }
  end
end

# Usage in controller:
# app/controllers/api/v1/dni_controller.rb

module Api
  module V1
    class DniController < ApplicationController
      def verify
        result = DniVerificationService.new(params[:dni]).call

        if result[:success]
          render json: result[:data], status: :ok
        else
          render json: { error: result[:error] }, status: :unprocessable_entity
        end
      end
    end
  end
end

# Usage in model:
# app/models/user.rb

class User < ApplicationRecord
  validates :dni, presence: true, length: { is: 8 }

  # Callback to auto-fill names from DNI
  before_validation :fetch_dni_info, if: :will_save_change_to_dni?

  def verify_dni
    result = DniVerificationService.new(dni).call

    if result[:success]
      data = result[:data]
      update(
        nombres: data[:nombres],
        apellido_paterno: data[:apellido_paterno],
        apellido_materno: data[:apellido_materno],
        nombre_completo: data[:nombre_completo],
        dni_verified: true,
        dni_verified_at: Time.current
      )
    else
      errors.add(:dni, result[:error])
      false
    end
  end

  private

  def fetch_dni_info
    return unless dni.present? && dni.length == 8

    result = DniVerificationService.new(dni).call

    if result[:success]
      data = result[:data]
      self.nombres = data[:nombres]
      self.apellido_paterno = data[:apellido_paterno]
      self.apellido_materno = data[:apellido_materno]
      self.nombre_completo = data[:nombre_completo]
    end
  rescue StandardError => e
    Rails.logger.error "Failed to fetch DNI info: #{e.message}"
    # Don't block user creation if DNI service fails
  end
end

# Usage in background job:
# app/jobs/verify_dni_job.rb

class VerifyDniJob < ApplicationJob
  queue_as :default

  def perform(user_id)
    user = User.find(user_id)
    result = DniVerificationService.new(user.dni).call

    if result[:success]
      user.update(
        dni_verified: true,
        dni_verified_at: Time.current,
        **result[:data]
      )
    else
      user.update(dni_verified: false)
      Rails.logger.warn "DNI verification failed for user #{user.id}: #{result[:error]}"
    end
  end
end
