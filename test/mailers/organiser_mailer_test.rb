require "test_helper"

class OrganiserMailerTest < ActionMailer::TestCase
  test "approval_status" do
    mail = OrganiserMailer.approval_status
    assert_equal "Approval status", mail.subject
    assert_equal ["to@example.org"], mail.to
    assert_equal ["from@example.com"], mail.from
    assert_match "Hi", mail.body.encoded
  end

end
