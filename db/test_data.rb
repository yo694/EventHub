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
#   ananya.organiser@example.com    organiser, approved
#   karan.rejected@example.com      organiser, rejected
#   rohit.deactivated@example.com   attendee, account deactivated
#   meera / aditya / kavya / farhan .attendee@example.com   attendees

abort "Refusing to load test data outside development" unless Rails.env.development?

PASSWORD = "test1234"

ActiveRecord::Base.transaction do
  # Admin from the normal seeds
  load Rails.root.join("db/seeds.rb")

  def upsert_user(email:, full_name:, phone:, role:, approval: :pending, status: :active, reason: nil)
    User.find_or_create_by!(email: email) do |u|
      u.full_name = full_name
      u.phone_number = phone
      u.password = PASSWORD
      u.role = role
      u.account_status = status
      u.organiser_approval_status = approval
      u.rejection_reason = reason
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

  # Batch 2 users
  ananya = upsert_user(email: "ananya.organiser@example.com", full_name: "Ananya Das",
                       phone: "9876500007", role: :organiser, approval: :approved)
  upsert_user(email: "karan.rejected@example.com", full_name: "Karan Malhotra",
              phone: "9876500008", role: :organiser, approval: :rejected,
              reason: "Incomplete business details provided")
  upsert_user(email: "rohit.deactivated@example.com", full_name: "Rohit Verma",
              phone: "9876500009", role: :attendee, status: :deactivated)
  meera = upsert_user(email: "meera.attendee@example.com", full_name: "Meera Nair",
                      phone: "9876500010", role: :attendee)
  aditya = upsert_user(email: "aditya.attendee@example.com", full_name: "Aditya Joshi",
                       phone: "9876500011", role: :attendee)
  kavya = upsert_user(email: "kavya.attendee@example.com", full_name: "Kavya Menon",
                      phone: "9876500012", role: :attendee)
  farhan = upsert_user(email: "farhan.attendee@example.com", full_name: "Farhan Ali",
                       phone: nil, role: :attendee)

  categories = %w[Music Technology Sports Food Comedy Art Theatre Workshop].index_with do |name|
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
      tickets: [["General", 799, 100]], codes: [] },

    # Batch 2 events
    { title: "Hamlet Reimagined", category: "Theatre", organiser: ananya, venue: "Prithvi Theatre",
      city: "Mumbai", start: base + 2.days + 19.hours, hours: 3, status: :published,
      description: "A modern-dress staging of Hamlet. Starts in two days.",
      tickets: [["Balcony", 450, 80], ["Stalls", 900, 120]], codes: [["DRAMA25", 25, 40]] },
    { title: "Pottery for Beginners", category: "Workshop", organiser: ananya, venue: "Clay Studio",
      city: "Bengaluru", start: base + 6.days + 15.hours, hours: 3, status: :published,
      description: "Hands-on wheel throwing. Very limited seats.",
      tickets: [["Seat", 1800, 8]], codes: [["CLAYLAST", 10, 5, 4]] },
    { title: "Open Mic Poetry", category: "Art", organiser: ananya, venue: "Cafe Lit",
      city: "Kolkata", start: base + 4.days + 18.hours, hours: 2, status: :published,
      description: "Free entry: bring a poem or just listen.",
      tickets: [["Free Entry", 0, 60]], codes: [] },
    { title: "Goa Music Week", category: "Music", organiser: priya, venue: "Vagator Beach",
      city: "Goa", start: base + 60.days + 16.hours, hours: 7 * 24, status: :published,
      description: "Seven-day beach festival (the maximum length allowed).",
      tickets: [["Day Pass", 1499, 2000], ["Full Week", 7999, 800], ["Backstage", 19999, 25]],
      codes: [["GOAEARLY", 30, 100], ["OLDPROMO", 50, 100, 0, :expired], ["PAUSED", 40, 100, 0, :inactive]] },
    { title: "IPL Fan Screening", category: "Sports", organiser: rahul, venue: "Inorbit Mall Atrium",
      city: "Hyderabad", start: base + 18.days + 19.hours, hours: 4, status: :published,
      description: "Big-screen match screening with snacks.",
      tickets: [["Standing", 149, 300], ["Seated", 299, 150]], codes: [] },
    { title: "Startup Pitch Night", category: "Technology", organiser: ananya, venue: "91springboard",
      city: "Delhi", start: base + 25.days + 18.hours, hours: 4, status: :published,
      description: "Ten founders pitch to a live panel of investors.",
      tickets: [["Audience", 299, 200], ["Founder Slot", 2500, 10]], codes: [["PITCH10", 10, 50]] },
    { title: "Biryani Masterclass", category: "Food", organiser: rahul, venue: "Taj Krishna Kitchen",
      city: "Hyderabad", start: base + 35.days + 11.hours, hours: 4, status: :draft,
      description: "Draft: chef confirmation pending.",
      tickets: [["Participant", 2499, 20]], codes: [] },
    { title: "Improv Jam", category: "Comedy", organiser: ananya, venue: "Canvas Laugh Club",
      city: "Noida", start: base + 9.days + 20.hours, hours: 2, status: :cancelled,
      description: "Cancelled: performers unavailable.",
      tickets: [["General", 399, 100]], codes: [] }
  ]

  # Batch 3: 20 more published events
  batch3 = [
    ["Retro Bollywood Night", "Music", "Hard Rock Cafe", "Bengaluru"],
    ["Carnatic Classics Concert", "Music", "Music Academy", "Chennai"],
    ["EDM Rooftop Party", "Music", "Skyye Lounge", "Bengaluru"],
    ["Cloud Native Conference", "Technology", "HICC", "Hyderabad"],
    ["React India Workshop", "Technology", "WeWork Galaxy", "Bengaluru"],
    ["Cybersecurity Bootcamp", "Technology", "IIT Bombay Auditorium", "Mumbai"],
    ["Corporate Cricket Cup", "Sports", "Gymkhana Ground", "Pune"],
    ["Cyclothon Sunrise Ride", "Sports", "Cubbon Park", "Bengaluru"],
    ["Yoga by the Lake", "Sports", "Hussain Sagar Lakefront", "Hyderabad"],
    ["Chai & Chaat Trail", "Food", "Chandni Chowk", "Delhi"],
    ["Wine & Cheese Evening", "Food", "Sula Vineyards", "Nashik"],
    ["Vegan Baking Class", "Food", "The Baker's Table", "Kochi"],
    ["Sketch Comedy Special", "Comedy", "Kenny's Comedy Club", "Hyderabad"],
    ["Roast Battle Night", "Comedy", "Bonobo", "Mumbai"],
    ["Photography Walk", "Art", "Fort Kochi Heritage Zone", "Kochi"],
    ["Mural Painting Day", "Art", "Lodhi Art District", "Delhi"],
    ["Shakespeare in the Park", "Theatre", "Jayanagar Park", "Bengaluru"],
    ["Kathakali Showcase", "Theatre", "Kerala Kalamandalam", "Thrissur"],
    ["Public Speaking Masterclass", "Workshop", "British Council", "Chennai"],
    ["Candle Making Workshop", "Workshop", "Craft Collective", "Jaipur"]
  ]
  b3_organisers = [priya, rahul, ananya]
  batch3.each_with_index do |(title, cat, venue, city), i|
    price = [0, 249, 399, 599, 899, 1299][i % 6]
    events_data << {
      title: title, category: cat, organiser: b3_organisers[i % 3], venue: venue, city: city,
      start: base + (3 + i * 4).days + (10 + i % 9).hours, hours: [2, 3, 4, 6, 8][i % 5],
      status: :published, description: "#{title} at #{venue}, #{city}.",
      tickets: price.zero? ? [["Free Pass", 0, 100 + i * 10]] :
                             [["General", price, 100 + i * 20], ["Premium", price * 2, 20 + i]],
      codes: i.even? && price.positive? ? [["SAVE#{10 + i}", 10 + i, 50]] : []
    }
  end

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
      # code, percent, max uses, [already used], [:expired | :inactive]
      d[:codes].each do |code, pct, max, used = 0, state = nil|
        event.discount_codes.create!(
          code: code, discount_percentage: pct, max_uses: max, used_count: used,
          expires_at: state == :expired ? 1.day.ago : d[:start],
          active: state != :inactive
        )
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
    [rahul, "Sunburn Indie Night", { "VIP" => 2 }, nil], # organiser booking someone else's event

    # Batch 2 bookings
    [meera, "Hamlet Reimagined", { "Stalls" => 2 }, "DRAMA25"],
    [aditya, "Hamlet Reimagined", { "Balcony" => 4, "Stalls" => 2 }, nil], # max 6 seats
    [kavya, "Pottery for Beginners", { "Seat" => 6 }, "CLAYLAST"],          # 6 of 8 seats gone, code now used up
    [farhan, "Pottery for Beginners", { "Seat" => 1 }, nil],                 # 1 seat left
    [meera, "Open Mic Poetry", { "Free Entry" => 2 }, nil],
    [aditya, "Goa Music Week", { "Full Week" => 2, "Backstage" => 1 }, "GOAEARLY"],
    [kavya, "Goa Music Week", { "Day Pass" => 5 }, nil],
    [farhan, "IPL Fan Screening", { "Seated" => 3 }, nil],
    [arjun, "Startup Pitch Night", { "Audience" => 2 }, "PITCH10"],
    [sneha, "Goa Music Week", { "Backstage" => 1 }, nil],
    [priya, "Startup Pitch Night", { "Founder Slot" => 1 }, nil],
    [vikram, "Street Food Festival", { "Day Pass" => 2 }, nil, :cancelled],
    [meera, "Rails & Ruby Meetup", { "Standard" => 1 }, nil, :cancelled]
  ]

  # Batch 3 bookings: two attendees on each new event
  b3_attendees = [arjun, sneha, vikram, meera, aditya, kavya, farhan]
  batch3.each_with_index do |(title, *), i|
    ticket = events.fetch(title).ticket_types.order(:id).first.name
    2.times do |k|
      bookings << [b3_attendees[(i + k * 3) % b3_attendees.size], title, { ticket => 1 + (i + k) % 4 }, nil]
    end
  end

  bookings.each do |user, title, items, code, final_status = nil|
    event = events.fetch(title)
    next if user.bookings.where(event: event).exists?

    booking = user.bookings.new(event: event, discount_code_text: code)
    items.each do |type_name, qty|
      booking.booking_items.build(ticket_type: event.ticket_types.find_by!(name: type_name), quantity: qty)
    end
    booking.save!
    booking.discount_code&.increment!(:used_count)
    booking.update!(status: final_status) if final_status
  end
end

puts "Test data loaded:"
puts "  users:          #{User.count}"
puts "  categories:     #{Category.count}"
puts "  events:         #{Event.count} (#{Event.published.count} published)"
puts "  ticket types:   #{TicketType.count}"
puts "  discount codes: #{DiscountCode.count}"
puts "  bookings:       #{Booking.count}"
