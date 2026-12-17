class ApplicationMailer < ActionMailer::Base
  # Must be an address your SMTP provider allows you to send from.
  default from: -> { ENV.fetch("MAIL_FROM", "Lovento <no-reply@lovento.local>") }
  layout "mailer"
end
