class TicketTypesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_event
  before_action :authorize_organiser!
  before_action :set_ticket_type, only: [:edit, :update, :destroy]

  def new
    @ticket_type = @event.ticket_types.new
  end

  def create
    @ticket_type = @event.ticket_types.new(ticket_type_params)

    if @ticket_type.save
      redirect_to events_path, notice: "Ticket type created successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @ticket_type.update(ticket_type_params)
      redirect_to events_path, notice: "Ticket type updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @ticket_type.destroy
    redirect_to events_path, notice: "Ticket type deleted successfully."
  end

  private

  def set_event
    @event = Event.find(params[:event_id])
  end

  def set_ticket_type
    @ticket_type = @event.ticket_types.find(params[:id])
  end

  def authorize_organiser!
    unless current_user.organiser? && @event.user_id == current_user.id
      redirect_to root_path, alert: "You are not authorized."
    end
  end

  def ticket_type_params
    params.require(:ticket_type).permit(:name, :price, :total_seats)
  end
end