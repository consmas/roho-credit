module Api
  class FinancingApplicationsController < BaseController
    def create
      application = current_merchant.financing_applications.new(financing_params)
      application.request_ip = request.remote_ip

      if application.save
        AuditLog.record!(
          merchant: current_merchant,
          record: application,
          event_type: "financing_application.created",
          data: log_payload(application)
        )

        enqueue_webhook(application, "financing_application.created")

        render json: response_payload(application), status: :created
      else
        render json: { errors: application.errors.full_messages }, status: :unprocessable_entity
      end
    end

    def show
      application = current_merchant.financing_applications.find(params[:id])
      render json: response_payload(application)
    end

    private

    def financing_params
      params.require(:financing_application).permit(
        :institution_id,
        :external_order_id,
        :amount_cents,
        :amount_ghs,
        :currency,
        :customer_first_name,
        :customer_last_name,
        :customer_email,
        :customer_phone,
        :customer_date_of_birth,
        :customer_address,
        :customer_city,
        :customer_country,
        :id_number,
        :employment_status,
        :employer_name,
        :monthly_income_cents,
        :monthly_income_ghs,
        :consent_given,
        metadata: {}
      )
    end

    def response_payload(application)
      {
        id: application.id,
        status: application.status,
        institution: {
          id: application.institution_id,
          name: application.institution.name
        },
        order: {
          external_id: application.external_order_id,
          amount_cents: application.amount_cents,
          currency: application.currency
        },
        customer: {
          first_name: application.customer_first_name,
          last_name: application.customer_last_name,
          email: application.customer_email,
          phone: application.customer_phone
        },
        consented_at: application.consented_at
      }
    end

    def log_payload(application)
      {
        external_order_id: application.external_order_id,
        institution_id: application.institution_id,
        amount_cents: application.amount_cents,
        currency: application.currency,
        consent_given: application.consent_given,
        request_ip: application.request_ip
      }
    end

    def enqueue_webhook(application, event)
      return if current_merchant.webhook_url.blank?

      WebhookDispatchJob.perform_later(
        current_merchant.id,
        event,
        response_payload(application).merge(event: event)
      )
    end
  end
end
