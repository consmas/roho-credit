class CheckoutController < ActionController::Base
  protect_from_forgery with: :null_session

  def popup
    @institutions = Institution.active.order(:name)
  end
end
