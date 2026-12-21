class ApplicationController < ActionController::Base
  include Pagy::Method
  def after_sign_in_path_for(resource)
    if resource.admin?
      admin_dashboard_path
    elsif resource.organiser?
      events_path
    else
      root_path
    end
  end

end