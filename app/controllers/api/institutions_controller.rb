module Api
  class InstitutionsController < BaseController
    def index
      institutions = Institution.active.order(:name)
      render json: institutions.as_json(only: %i[id name contact_email])
    end
  end
end
