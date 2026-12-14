class RegistrationsController < Devise::RegistrationsController

  private

  def sign_up_params
    params.require(:user).permit(
      :full_name,
      :email,
      :password,
      :password_confirmation,
      :phone_number
    ).merge(
      role: permitted_registration_role
    )
  end

  def permitted_registration_role
    requested_role = params.dig(:user, :role)

    %w[attendee organiser].include?(requested_role) ? requested_role : "attendee"
  end

end