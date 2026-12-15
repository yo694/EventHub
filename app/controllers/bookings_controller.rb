class BookingsController < ApplicationController
  before_action :authenticate_user!
  before_action :authorize_attendee!
  before_action :set_event, only: [:new, :create]
  before_action :set_booking, only: [:show, :destroy]

  def index
    @bookings = current_user.bookings.includes(:event, :booking_items)
  end

  def show
  end

  def new
    @booking = @event.bookings.new

    @event.ticket_types.each do |ticket_type|
      @booking.booking_items.build(ticket_type: ticket_type)
    end
  end

  def create
    @booking = @event.bookings.new(booking_params)
    @booking.user = current_user

    if @booking.save
      redirect_to booking_path(@booking),
                  notice: "Booking created successfully."
    else
      @event.ticket_types.each do |ticket_type|
        unless @booking.booking_items.any? { |item| item.ticket_type_id == ticket_type.id }
          @booking.booking_items.build(ticket_type: ticket_type)
        end
      end

      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    if @booking.event.start_time <= 24.hours.from_now
      redirect_to booking_path(@booking),
                  alert: "Bookings can only be cancelled at least 24 hours before the event."
      return
    end

    if @booking.update(status: :cancelled)
      redirect_to bookings_path, notice: "Booking cancelled successfully."
    else
      redirect_to booking_path(@booking),
                  alert: "Unable to cancel booking."
    end
  end

  private

  def booking_params
    params.require(:booking).permit(
      booking_items_attributes: [
        :id,
        :ticket_type_id,
        :quantity
      ]
    )
  end

  def set_event
    @event = Event.find(params[:event_id])
  end

  def set_booking
    @booking = current_user.bookings.find(params[:id])
  end

  def authorize_attendee!
    unless current_user.attendee?
      redirect_to root_path, alert: "Only attendees can manage bookings."
    end
  end
end
