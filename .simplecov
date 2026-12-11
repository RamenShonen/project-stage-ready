SimpleCov.start do
  enable_coverage :line
  track_files "app/**/*.rb"
  add_filter do |file|
    !file.filename.start_with?(File.join(SimpleCov.root, "app/"))
  end
end
