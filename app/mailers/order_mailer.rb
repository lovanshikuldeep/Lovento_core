class OrderMailer < ApplicationMailer
  helper :order_mailer

  # Sent to the customer right after an order is placed.
  def confirmation(order)
    @order = order
    @user = order.user

    mail to: email_address_with_name(@user.email, @user.name),
         subject: "We've received your order #{order.number}"
  end
end
