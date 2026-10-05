module ApplicationHelper
  def initials(user)
    user.display_name.split.first(2).map(&:first).join.upcase
  end

  def avatar_class(user)
    "avatar tone-#{user.id.to_i % 5}"
  end

  def icon(name, size: 20)
    paths = {
      "home" => '<path d="m3 10 9-7 9 7v10a1 1 0 0 1-1 1h-5v-7H9v7H4a1 1 0 0 1-1-1z"/>',
      "compass" => '<circle cx="12" cy="12" r="9"/><path d="m16 8-3 5-5 3 3-5z"/>',
      "heart" => '<path d="M20.8 4.6a5.5 5.5 0 0 0-7.8 0L12 5.7l-1.1-1.1a5.5 5.5 0 0 0-7.8 7.8L12 21l8.8-8.6a5.5 5.5 0 0 0 0-7.8z"/>',
      "comment" => '<path d="M21 11.5a8.4 8.4 0 0 1-.9 3.8 8.5 8.5 0 0 1-7.6 4.7 8.4 8.4 0 0 1-3.8-.9L3 21l1.9-5.7a8.4 8.4 0 0 1-.9-3.8 8.5 8.5 0 0 1 4.7-7.6 8.4 8.4 0 0 1 3.8-.9h.5a8.5 8.5 0 0 1 8 8z"/>',
      "bookmark" => '<path d="M6 3h12v18l-6-4-6 4z"/>',
      "plus" => '<path d="M12 5v14M5 12h14"/>',
      "search" => '<circle cx="10.5" cy="10.5" r="6.5"/><path d="m16 16 5 5"/>',
      "arrow" => '<path d="M5 12h14m-6-6 6 6-6 6"/>',
      "pin" => '<path d="M20 10c0 6-8 12-8 12S4 16 4 10a8 8 0 1 1 16 0z"/><circle cx="12" cy="10" r="2.5"/>',
      "shield" => '<path d="m12 3 8 3v6c0 5-8 9-8 9s-8-4-8-9V6z"/><path d="m8 12 3 3 5-6"/>',
      "logout" => '<path d="M9 4H4v16h5m5-12 4 4-4 4M8 12h12"/>',
      "user" => '<circle cx="12" cy="8" r="4"/><path d="M4 21v-2a8 8 0 0 1 16 0v2"/>',
      "camera" => '<path d="M3 7h4l2-3h6l2 3h4v14H3z"/><circle cx="12" cy="13" r="4"/>'
    }
    content_tag(:svg, paths.fetch(name, paths["compass"]).html_safe, width: size, height: size, viewBox: "0 0 24 24", fill: "none", stroke: "currentColor", "stroke-width": 1.6, "stroke-linecap": "round", "stroke-linejoin": "round", "aria-hidden": true)
  end

  def photo_for(post, **options)
    if post.photo.attached?
      image_tag post.photo, **options
    elsif post.demo_image.present?
      image_tag "/demo/#{post.demo_image}.jpg", **options
    end
  end
end
