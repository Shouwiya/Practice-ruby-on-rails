# Fictional local demo content. Existing records are never overwritten.
# Demo account passwords are random, discarded, and never printed.
abort "Demo seeds are for development only." unless Rails.env.development?
people = [
  ["sara", "Sara Khan", "Taking the scenic route. Collecting places, light, and small stories."],
  ["ali", "Ali Raza", "Architecture, side streets, and things hiding in plain sight."],
  ["maya", "Maya Hassan", "Coffee first. Then we see where the day goes."],
  ["zain", "Zain Ahmed", "Usually outside. Always looking up."]
]
users = people.map do |username, name, bio|
  User.find_or_create_by!(username: username) do |user|
    user.email_address = "#{username}@example.test"
    user.display_name = name
    user.bio = bio
    user.password = SecureRandom.hex(24)
  end
end
moments = [
  [0, "Somewhere the noise stops", "We took the long way up. No signal, no schedule. Just the sort of silence you wish you could bring home in your pocket.", "Into the mountains", "Nature", "mountains"],
  [1, "A city, between chapters", "Walked past this street a hundred times. Today I put my phone away long enough to actually see it.", "The city after dark", "Architecture", "street"],
  [2, "The first good thing of the day", "A slow morning, a warm cup, and absolutely nowhere to rush. Keeping this one simple.", "At the corner table", "Food", "coffee"],
  [3, "Taking the coast road", "The turn we almost missed became the best part of the trip. A reminder to leave a little room for getting lost.", "Along the coast", "Travel", "coast"],
  [0, "Less on the itinerary", "One more day here would never be enough. But a photograph and a few words will have to do.", "A little further north", "Travel", "mountains"],
  [2, "An ordinary kind of beautiful", "Nothing big happened today. The coffee was good, the conversation was better. That counts.", "A familiar place", "Everyday", "coffee"]
]
posts = moments.each_with_index.map do |(person, title, caption, location, topic, image), i|
  users[person].posts.find_or_create_by!(title: title) do |post|
    post.assign_attributes(caption: caption, location: location, topic: topic, demo_image: image, created_at: (i * 5 + 1).hours.ago)
  end
end
posts.each_with_index do |post, i|
  users.reject { |user| user == post.user }.first(2).each { |user| Like.find_or_create_by!(user: user, post: post) }
  Comment.find_or_create_by!(post: post, user: users[(i + 1) % users.length], body: ["This is my reminder to take the long way home.", "The light here is lovely.", "A little moment, well noticed."][i % 3])
end
Follow.find_or_create_by!(follower: users[0], followed: users[1])
puts "Demo community ready: #{User.count} members and #{Post.count} posts. Create your own account in the browser."
