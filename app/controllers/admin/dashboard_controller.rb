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
      @organiser.update(organiser_approval_status: :approved)
      redirect_to admin_dashboard_path, notice: "Organiser approved successfully."
    elsif params[:status] == "rejected"
      @organiser.update(organiser_approval_status: :rejected)
      redirect_to admin_dashboard_path, notice: "Organiser rejected successfully."
    end
  end

  private

  def authorize_admin!
    unless current_user&.admin?
      redirect_to root_path, alert: "Only admins can access this page."
    end
  end

end