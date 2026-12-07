require "rails_helper"

RSpec.describe EquipmentReservation, type: :model do
  let(:organization) { Organization.create!(name: "Aurora Live") }
  let(:equipment) { organization.equipment_items.create!(name: "Wireless Rack A") }
  let(:production) do
    organization.productions.create!(
      name: "Demo Show", venue: "Demo Theatre", show_date: Date.current, crew_call_at: Time.current
    )
  end
  let(:start_time) { Time.utc(2026, 12, 9, 6) }

  it "rejects overlaps but permits the same item to be reserved back-to-back" do
    existing = reserve(start_time, start_time + 2.hours)
    expect(existing.book).to be(true)

    conflict = reserve(start_time + 1.hour, start_time + 3.hours)
    expect(conflict.book).to be(false)
    expect(conflict.errors[:base]).to include(described_class::CONFLICT_MESSAGE)
    expect(reserve(start_time + 2.hours, start_time + 3.hours).book).to be(true)
  end

  it "includes both Hong Kong calendar dates and frees the day after the end date" do
    first_day = Date.new(2026, 12, 9)
    last_day = first_day.next_day
    reservation = reserve_dates(first_day, last_day)
    expect(reservation.book_by_date).to be(true)
    expect(reservation.reload.booked_from).to eq(first_day)
    expect(reservation.booked_through).to eq(last_day)

    conflict = reserve_dates(last_day, last_day)
    expect(conflict.book_by_date).to be(false)
    expect(conflict.errors[:base]).to include(described_class::CONFLICT_MESSAGE)

    next_day = last_day.next_day
    expect(reserve_dates(next_day, next_day).book_by_date).to be(true)
  end

  it "rejects an end date before the start date" do
    start_date = Date.new(2026, 12, 9)
    reservation = reserve_dates(start_date, start_date.prev_day)

    expect(reservation.book_by_date).to be(false)
    expect(reservation.errors[:ends_on]).to include("must be on or after the start date")
  end

  it "enforces the overlap rule in PostgreSQL even if model validation is bypassed" do
    reserve(start_time, start_time + 2.hours).save!

    expect {
      described_class.transaction(requires_new: true) do
        described_class.insert_all!([ {
          production_id: production.id, equipment_item_id: equipment.id,
          starts_at: start_time + 1.hour, ends_at: start_time + 3.hours
        } ])
      end
    }.to raise_error(ActiveRecord::StatementInvalid) { |error| expect(error.cause).to be_a(PG::ExclusionViolation) }
  end

  it "preserves cancelled records and frees their reservation times" do
    reservation = reserve(start_time, start_time + 2.hours)
    reservation.save!
    reservation.cancel!

    expect(reservation.reload.cancelled_at).to be_present
    expect(reserve(start_time, start_time + 2.hours).book).to be(true)
  end

  it "rejects broken, under-repair, and retired equipment" do
    %i[broken under_repair retired].each do |condition|
      equipment.update!(condition: condition)
      reservation = reserve(start_time, start_time + 2.hours)
      expect(reservation.book).to be(false)
      expect(reservation.errors[:equipment_item]).to include("must be operational to reserve it")
    end
  end

  it "rejects an end at or before the start and equipment from a different company" do
    other_org = Organization.create!(name: "Northline Events")
    foreign_item = other_org.equipment_items.create!(name: "Wireless Rack B")
    reservation = reserve(start_time, start_time)
    reservation.equipment_item = foreign_item

    expect(reservation).not_to be_valid
    expect(reservation.errors[:ends_at]).not_to be_empty
    expect(reservation.errors[:equipment_item]).to include("must belong to the production's organization")
  end

  def reserve(starts_at, ends_at)
    production.equipment_reservations.build(equipment_item: equipment, starts_at: starts_at, ends_at: ends_at)
  end

  def reserve_dates(starts_on, ends_on)
    production.equipment_reservations.build(equipment_item: equipment, starts_on: starts_on, ends_on: ends_on)
  end
end
