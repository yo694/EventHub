# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

email = "admin@gmail.com"
password = "kpass123"

if User.exists?(email: email,role: :admin)
  puts "Admin data already exists"
else
  User.create!( full_name: "Admin",
    email: email,
    password: password,
    role: :admin,
    account_status: :active
  )

  puts "Admin data inserted successfully."
end



