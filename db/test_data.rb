# Development test data for EventHub.
# Run with: bin/rails runner db/test_data.rb
# Safe to re-run: records are looked up by email / name / title before creating.
#
# Test accounts (all use password "test1234"):
#   admin@gmail.com            admin (from db/seeds.rb, password "kpass123")
#   priya.organiser@example.com     organiser, approved
#   rahul.organiser@example.com     organiser, approved
#   neha.pending@example.com        organiser, pending approval
#   arjun.attendee@example.com      attendee
#   sneha.attendee@example.com      attendee
#   vikram.attendee@example.com     attendee

abort "Refusing to load test data outside development" unless Rails.env.development?

PASSWORD = "test1234"

ActiveRecord::Base.transaction do
  # Admin from the normal seeds
  load Rails.root.join("db/seeds.rb")

  def upsert_user(email:, full_name:, phone:, role:, approval: :pending)
    User.find_or_create_by!(email: email) do |u|
      u.full_name = full_name
      u.phone_number = phone
      u.password = PASSWORD
      u.role = role
      u.account_status = :active
      u.organiser_approval_status = approval
    end
  end

  priya = upsert_user(email: "priya.organiser@example.com", full_name: "Priya Sharma",
                      phone: "9876500001", role: :organiser, approval: :approved)
  rahul = upsert_user(email: "rahul.organiser@example.com", full_name: "Rahul Mehta",
                      phone: "9876500002", role: :organiser, approval: :approved)
  upsert_user(email: "neha.pending@example.com", full_name: "Neha Iyer",
              phone: "9876500003", role: :organiser, approval: :pending)
  arjun = upsert_user(email: "arjun.attendee@example.com", full_name: "Arjun Reddy",
                      phone: "9876500004", role: :attendee)
  sneha = upsert_user(email: "sneha.attendee@example.com", full_name: "Sneha Kapoor",
                      phone: "9876500005", role: :attendee)
  vikram = upsert_user(email: "vikram.attendee@example.com", full_name: "Vikram Singh",
                       phone: "9876500006", role: :attendee)

  categories = %w[Music Technology Sports Food Comedy Art].index_with do |name|
    Category.where("LOWER(name) = ?", name.downcase).first || Category.create!(name: name)
  end

  base = Time.current.beginning_of_day

  events_data = [
    { title: "Sunburn Indie Night", category: "Music", organiser: priya, venue: "Phoenix Arena",
      city: "Hyderabad", start: base + 10.days + 18.hours, hours: 5, status: :published,
      description: "An evening of live indie bands and DJ sets.",
      tickets: [["General", 999, 300], ["VIP", 2999, 50]], codes: [["INDIE10", 10, 100]] },
    { title: "Rails & Ruby Meetup", category: "Technology", organiser: rahul, venue: "T-Hub",
      city: "Hyderabad", start: base + 5.days + 10.hours, hours: 6, status: :published,
      description: "Talks on Rails 7, Hotwire and testing, plus networking.",
      tickets: [["Standard", 0, 120], ["Workshop Pass", 499, 30]], codes: [] },
    { title: "City Marathon 2027", category: "Sports", organiser: priya, venue: "Marine Drive",
      city: "Mumbai", start: base + 30.days + 5.hours, hours: 6, status: :published,
      description: "10K and half-marathon runs along the seafront.",
      tickets: [["10K", 799, 500], ["Half Marathon", 1499, 300]], codes: [["RUN20", 20, 50]] },
    { title: "Street Food Festival", category: "Food", organiser: rahul, venue: "Jawaharlal Nehru Stadium",
      city: "Chennai", start: base + 14.days + 12.hours, hours: 48, status: :published,
      description: "Two days of regional street food from 60 stalls.",
      tickets: [["Day Pass", 199, 1000], ["Weekend Pass", 349, 500]], codes: [["FOODIE15", 15, 200]] },
    { title: "Stand-up Saturday", category: "Comedy", organiser: priya, venue: "The Habitat",
      city: "Mumbai", start: base + 8.days + 20.hours, hours: 2, status: :published,
      description: "Five comics, one mic, two hours of laughs.",
      tickets: [["Regular", 599, 150], ["Front Row", 1199, 20]], codes: [] },
    { title: "Modern Art Expo", category: "Art", organiser: rahul, venue: "Lalit Kala Akademi",
      city: "Delhi", start: base + 21.days + 11.hours, hours: 72, status: :published,
      description: "Contemporary works from 40 emerging artists.",
      tickets: [["Entry", 299, 400]], codes: [["ART5", 5, 300]] },
    { title: "AI Builders Summit", category: "Technology", organiser: priya, venue: "NIMHANS Convention Centre",
      city: "Bengaluru", start: base + 45.days + 9.hours, hours: 9, status: :draft,
      description: "Draft: agenda still being finalised.",
      tickets: [["Early Bird", 1999, 200]], codes: [] },
    { title: "Monsoon Jazz Evening", category: "Music", organiser: rahul, venue: "Blue Frog",
      city: "Pune", start: base + 12.days + 19.hours, hours: 3, status: :cancelled,
      description: "Cancelled due to venue unavailability.",
      tickets: [["General", 799, 100]], codes: [] }
  ]

  events = events_data.to_h do |d|
    event = Event.find_or_initialize_by(title: d[:title])
    if event.new_record?
      event.assign_attributes(
        description: d[:description], venue: d[:venue], city: d[:city],
        start_time: d[:start], end_time: d[:start] + d[:hours].hours,
        user: d[:organiser], category: categories.fetch(d[:category]), status: d[:status]
      )
      event.save!
      d[:tickets].each { |name, price, seats| event.ticket_types.create!(name: name, price: price, total_seats: seats) }
      d[:codes].each do |code, pct, max|
        event.discount_codes.create!(code: code, discount_percentage: pct, max_uses: max, expires_at: d[:start])
      end
    end
    [d[:title], event]
  end

  # A few bookings by attendees on published events
  bookings = [
    [arjun, "Sunburn Indie Night", { "General" => 2 }, "INDIE10"],
    [arjun, "Rails & Ruby Meetup", { "Standard" => 1, "Workshop Pass" => 1 }, nil],
    [sneha, "Street Food Festival", { "Weekend Pass" => 4 }, "FOODIE15"],
    [sneha, "Stand-up Saturday", { "Front Row" => 2 }, nil],
    [vikram, "City Marathon 2027", { "Half Marathon" => 1 }, "RUN20"],
    [vikram, "Modern Art Expo", { "Entry" => 3 }, nil],
    [rahul, "Sunburn Indie Night", { "VIP" => 2 }, nil] # organiser booking someone else's event
  ]

  bookings.each do |user, title, items, code|
    event = events.fetch(title)
    next if user.bookings.where(event: event).exists?

    booking = user.bookings.new(event: event, discount_code_text: code)
    items.each do |type_name, qty|
      booking.booking_items.build(ticket_type: event.ticket_types.find_by!(name: type_name), quantity: qty)
    end
    booking.save!
    booking.discount_code&.increment!(:used_count)
  end
end

puts "Test data loaded:"
puts "  users:          #{User.count}"
puts "  categories:     #{Category.count}"
puts "  events:         #{Event.count} (#{Event.published.count} published)"
puts "  ticket types:   #{TicketType.count}"
puts "  discount codes: #{DiscountCode.count}"
puts "  bookings:       #{Booking.count}"
