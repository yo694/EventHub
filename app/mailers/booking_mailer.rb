class BookingMailer < ApplicationMailer
  def confirmation(booking)
    @booking = booking
    @event = booking.event
    @booking_items = booking.booking_items.includes(:ticket_type)

    mail(
      to: booking.user.email,
      from: "admin@gmail.com",
      subject: "Booking Confirmation - #{@event.title}"
    )
  end

  def organiser_booking_notification(booking)
    @booking = booking
    @event = booking.event
    @organiser = @event.user
    @attendee = booking.user
    @booking_items = booking.booking_items.includes(:ticket_type)

    mail(
      to: @organiser.email,
      from: "admin@gmail.com",
      subject: "New Booking Received - #{@event.title}"
    )
  end

  def organiser_cancellation_notification(booking)
    @booking = booking
    @event = booking.event
    @organiser = @event.user
    @attendee = booking.user

    mail(
      to: @organiser.email,
      from: "admin@gmail.com",
      subject: "Booking Cancelled - #{@event.title}"
    )
  end
end
