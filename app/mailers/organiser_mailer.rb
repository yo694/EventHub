class OrganiserMailer < ApplicationMailer
  def approval_status(organiser, status)
    @organiser = organiser
    @status = status
    @rejection_reason = organiser.rejection_reason

    mail(
      to: @organiser.email,
      from: "admin@gmail.com",
      subject: "Your EventHub organiser account has been #{@status}"
    )
  end
end