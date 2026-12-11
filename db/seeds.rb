# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

hosted_demo = Rails.env.production? && ENV["STAGEREADY_HOSTED_DEMO"] == "1"

if Rails.env.development? || hosted_demo
  aurora = Organization.find_or_create_by!(name: "Aurora Live")
  northline = Organization.find_or_create_by!(name: "Northline Events")

  if (password = ENV["STAGEREADY_DEMO_PASSWORD"].presence)
    abort "Choose a demo password of at least 12 characters and at most 72 bytes." if password.length < 12 || password.bytesize > 72

    ApplicationRecord.transaction do
      { aurora: aurora, northline: northline }.each do |slug, organization|
        manager = User.find_or_initialize_by(email: "pm.#{slug}@stage-ready.test")
        manager.update!(password: password) unless manager.persisted? && manager.authenticate(password)
        manager.memberships.find_or_initialize_by(organization: organization).update!(role: :production_manager)

        crew = User.find_or_initialize_by(email: "crew.#{slug}@stage-ready.test")
        crew.update!(password: password) unless crew.persisted? && crew.authenticate(password)
        membership = crew.memberships.find_or_initialize_by(organization: organization)
        membership.update!(role: :crew_member)

        additional_crew = User.find_or_initialize_by(email: "crew2.#{slug}@stage-ready.test")
        additional_crew.update!(password: password) unless additional_crew.persisted? && additional_crew.authenticate(password)
        additional_crew.memberships.find_or_initialize_by(organization: organization).update!(role: :crew_member)

        production = organization.productions.find_or_create_by!(name: "#{organization.name} Demo Show") do |show|
          call_time = Time.use_zone("Hong Kong") { 7.days.from_now.change(hour: 14) }
          show.venue = "Demo Theatre"
          show.show_date = call_time.to_date
          show.crew_call_at = call_time
        end
        assignment = membership.production_assignments.find_or_create_by!(production: production)

        if hosted_demo
          production.checklist_tasks.find_or_create_by!(title: "Verify audio patch") do |task|
            task.department = "Audio"
            task.production_assignment = assignment
          end
          production.production_issues.find_or_create_by!(title: "Confirm venue RF plan") do |issue|
            issue.department = "Audio"
            issue.severity = :critical
            issue.reported_by = crew
          end
          rack = organization.equipment_items.find_or_create_by!(name: "Demo Wireless Rack")
          unless production.equipment_reservations.exists?(equipment_item: rack)
            reservation = production.equipment_reservations.build(equipment_item: rack,
              starts_on: production.show_date, ends_on: production.show_date)
            raise ActiveRecord::RecordInvalid, reservation unless reservation.book_by_date
          end
          production.external_rentals.find_or_create_by!(item_name: "Demo LED bars") do |rental|
            rental.vendor_name = "Demo Rental Co"
            rental.quantity = 2
          end
        end
      end
    end
  else
    message = "Set STAGEREADY_DEMO_PASSWORD and run db:seed to load the demo accounts."
    hosted_demo ? abort(message) : warn(message)
  end
end
