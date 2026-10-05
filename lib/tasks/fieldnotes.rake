namespace :fieldnotes do
  desc "Promote an existing account: rake fieldnotes:promote[username]"
  task :promote, [:username] => :environment do |_task, args|
    abort "Supply your existing username in brackets." if args[:username].blank?
    user = User.find_by(username: args[:username].strip.downcase)
    abort "No account with that username. Sign up in the browser first." unless user
    user.update!(role: :admin)
    puts "Admin access granted to @#{user.username}. Sign in to the admin workspace."
  end
end
