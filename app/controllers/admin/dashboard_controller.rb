
class Admin::DashboardController < ApplicationController
  before_action :authenticate_user!
  before_action :authorize_admin!

  def index
    @pending_organisers = User.where(
      role: :organiser,
      organiser_approval_status: :pending
    )
  end

  def update
    @organiser = User.find(params[:id])

    if params[:status] == "approved"
      if @organiser.update(
        organiser_approval_status: :approved,
        rejection_reason: nil
      )
        OrganiserMailer.approval_status(@organiser, "approved").deliver_later

        redirect_to admin_dashboard_path,
                    notice: "Organiser approved successfully."
      else
        redirect_to admin_dashboard_path,
                    alert: @organiser.errors.full_messages.to_sentence
      end

    elsif params[:status] == "rejected"
      if @organiser.update(
        organiser_approval_status: :rejected,
        rejection_reason: params[:rejection_reason]
      )
        OrganiserMailer.approval_status(@organiser, "rejected").deliver_later

        redirect_to admin_dashboard_path,
                    notice: "Organiser rejected successfully."
      else
        redirect_to admin_dashboard_path,
                    alert: @organiser.errors.full_messages.to_sentence
      end
    end
  end

  private

  def authorize_admin!
    unless current_user&.admin?
      redirect_to root_path, alert: "Only admins can access this page."
    end
  end
end
