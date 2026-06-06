ActiveSupport::Notifications.subscribe('sales.deal_won') do |_name, _start, _finish, _id, payload|
  deal = payload[:deal]

  company = Relations::Company.find_by(id: deal.company_id)

  Relations::Company.transaction do
    company.interactions.create!(
      title: "System Milestone: Deal won",
      body: "The deal '#{deal.title}' was won. Revenue logged: #{deal.money}."
    )
  end

  company.upgrade_to_active_partner!
end

