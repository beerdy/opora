# Seed Reviews
Dir.glob(Rails.root.join('docs', 'images', 'reviews', '*')).each_with_index do |file_path, index|
  filename = File.basename(file_path)
  next if filename.start_with?('.') # Skip hidden files
  
  puts "Processing review image: #{filename}"
  
  review = Review.find_or_initialize_by(body: "Review based on #{filename} (Auto-generated)")
  
  if review.new_record?
    review.author = "Customer #{index + 1}"
    review.published = true
    review.sort_order = index
    review.photo.attach(io: File.open(file_path), filename: filename)
    
    if review.save
      puts "  Created review for #{filename}"
    else
      puts "  Failed to create review: #{review.errors.full_messages}"
    end
  else
    puts "  Review already exists"
  end
end
