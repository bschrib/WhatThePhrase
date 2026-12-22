source "https://rubygems.org"

# Add these to fix Ruby 3.4 removed stdlibs
gem "abbrev"
gem "mutex_m"
gem "ostruct"
# 2.240 or newer: older ones report a good upload from Xcode 27.2 as failed
gem "fastlane", ">= 2.240"

plugins_path = File.join(File.dirname(__FILE__), 'fastlane', 'Pluginfile')
eval_gemfile(plugins_path) if File.exist?(plugins_path)