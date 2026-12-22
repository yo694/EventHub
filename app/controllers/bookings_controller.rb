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

    begin
      booking_saved = Booking.transaction do
        @booking.booking_items.each do |item|
          ticket_type = TicketType.find(item.ticket_type_id)

          ticket_type.lock_version = params.dig(
            :ticket_type_lock_versions,
            item.ticket_type_id.to_s
          ).to_i

          ticket_type.touch
        end

        if @booking.save
          @booking.discount_code&.increment!(:used_count)
          true
        else
          raise ActiveRecord::Rollback
        end
      end

    rescue ActiveRecord::StaleObjectError
      @booking.errors.add(
        :base,
        "Ticket availability has changed. Please refresh the page and try again."
      )
      booking_saved = false
    end

    if booking_saved
      BookingMailer.confirmation(@booking).deliver_later
      BookingMailer.organiser_booking_notification(@booking).deliver_later

      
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
     if @booking.cancelled?
      redirect_to booking_path(@booking),
                alert: "This booking has already been cancelled."
     return
  end
    if @booking.event.start_time <= 24.hours.from_now
      redirect_to booking_path(@booking),
                  alert: "Bookings can only be cancelled at least 24 hours before the event."
      return
    end

    booking_cancelled = Booking.transaction do
      if @booking.update(status: :cancelled)
        @booking.discount_code&.decrement!(:used_count)
        true
      else
        false
      end
    end

    if booking_cancelled
      BookingMailer.organiser_cancellation_notification(@booking).deliver_later
      redirect_to bookings_path, notice: "Booking cancelled successfully."
    else
      redirect_to booking_path(@booking),
                  alert: "Unable to cancel booking."
    end
  end

  private

  def booking_params
    params.require(:booking).permit(
      :discount_code_text,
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