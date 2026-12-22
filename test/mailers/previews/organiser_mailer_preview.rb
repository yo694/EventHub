# Preview all emails at http://localhost:3000/rails/mailers/organiser_mailer
class OrganiserMailerPreview < ActionMailer::Preview

  # Preview this email at http://localhost:3000/rails/mailers/organiser_mailer/approval_status
  def approval_status
    OrganiserMailer.approval_status
  end

end
