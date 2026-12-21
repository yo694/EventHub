class DiscountCodesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_event
  before_action :authorize_event_owner!
  before_action :set_discount_code, only: [:edit, :update, :destroy]

  def new
    @discount_code = @event.discount_codes.new
  end

  def create
    @discount_code = @event.discount_codes.new(discount_code_params)

    if @discount_code.save
      redirect_to event_path(@event), notice: "Discount code created successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @discount_code.update(discount_code_params)
      redirect_to event_path(@event), notice: "Discount code updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @discount_code.destroy
      redirect_to event_path(@event), notice: "Discount code deleted successfully."
    else
      redirect_to event_path(@event), alert: "Unable to delete discount code."
    end
  end

  private

  def set_event
    @event = Event.find(params[:event_id])
  end

  def set_discount_code
    @discount_code = @event.discount_codes.find(params[:id])
  end

  def authorize_event_owner!
    unless current_user.organiser? && @event.user_id == current_user.id
      redirect_to root_path, alert: "You are not authorized to manage this discount code."
    end
  end

  def discount_code_params
    params.require(:discount_code).permit( :code,
                                                       :discount_percentage,
                                                       :max_uses,
                                                       :expires_at,
                                                       :active
                                                       )
  end
end