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
end
