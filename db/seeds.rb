# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

if Rails.env.development?
  aurora = Organization.find_or_create_by!(name: "Aurora Live")
  northline = Organization.find_or_create_by!(name: "Northline Events")

  if (password = ENV["STAGEREADY_DEMO_PASSWORD"].presence)
    abort "Choose a demo password of at least 12 characters." if password.length < 12

    ApplicationRecord.transaction do
      { aurora: aurora, northline: northline }.each do |slug, organization|
        manager = User.find_or_initialize_by(email: "pm.#{slug}@stage-ready.test")
        manager.update!(password: password)
        manager.memberships.find_or_initialize_by(organization: organization).update!(role: :production_manager)

        crew = User.find_or_initialize_by(email: "crew.#{slug}@stage-ready.test")
        crew.update!(password: password)
        membership = crew.memberships.find_or_initialize_by(organization: organization)
        membership.update!(role: :crew_member)

        additional_crew = User.find_or_initialize_by(email: "crew2.#{slug}@stage-ready.test")
        additional_crew.update!(password: password)
        additional_crew.memberships.find_or_initialize_by(organization: organization).update!(role: :crew_member)

        production = organization.productions.find_or_create_by!(name: "#{organization.name} Demo Show") do |show|
          call_time = Time.use_zone("Hong Kong") { 7.days.from_now.change(hour: 14) }
          show.venue = "Demo Theatre"
          show.show_date = call_time.to_date
          show.crew_call_at = call_time
        end
        membership.production_assignments.find_or_create_by!(production: production)
      end
    end
  else
    warn "Demo accounts were not created or updated. Set STAGEREADY_DEMO_PASSWORD and run db:seed to load them."
  end
end
