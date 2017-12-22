# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# Note that this schema.rb definition is the authoritative source for your
# database schema. If you need to create the application database on another
# system, you should be using db:schema:load, not running all the migrations
# from scratch. The latter is a flawed and unsustainable approach (the more migrations
# you'll amass, the slower it'll run and the greater likelihood for issues).
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema.define(version: 20171222161513) do

  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "answers", id: :serial, force: :cascade do |t|
    t.integer "user_id"
    t.integer "challenge_id"
    t.text "body"
    t.boolean "correct"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer "solution_id"
    t.index ["challenge_id"], name: "index_answers_on_challenge_id"
    t.index ["correct"], name: "index_answers_on_correct"
    t.index ["created_at"], name: "index_answers_on_created_at"
    t.index ["solution_id"], name: "index_answers_on_solution_id"
    t.index ["updated_at"], name: "index_answers_on_updated_at"
    t.index ["user_id"], name: "index_answers_on_user_id"
  end

  create_table "area_admins", force: :cascade do |t|
    t.bigint "user_id"
    t.bigint "area_id"
    t.index ["area_id"], name: "index_area_admins_on_area_id"
    t.index ["user_id"], name: "index_area_admins_on_user_id"
  end

  create_table "area_locations", id: :serial, force: :cascade do |t|
    t.integer "area_id"
    t.integer "location_id"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.boolean "approved", default: false
    t.boolean "included", default: true
    t.index ["area_id"], name: "index_area_locations_on_area_id"
    t.index ["location_id"], name: "index_area_locations_on_location_id"
  end

  create_table "areas", id: :serial, force: :cascade do |t|
    t.string "name", limit: 255
    t.datetime "created_at"
    t.datetime "updated_at"
    t.float "lat"
    t.float "lng"
    t.float "radius_miles"
    t.integer "last_edit", default: 0
    t.string "intro_image_file_name"
    t.string "intro_image_content_type"
    t.integer "intro_image_file_size"
    t.datetime "intro_image_updated_at"
    t.string "url"
    t.text "intro_text"
  end

  create_table "availabilities", id: :serial, force: :cascade do |t|
    t.time "start_time"
    t.time "end_time"
    t.integer "week_day"
    t.integer "location_id"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.index ["location_id"], name: "index_availabilities_on_location_id"
  end

  create_table "categories", force: :cascade do |t|
    t.string "name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "challenge_categories", force: :cascade do |t|
    t.bigint "challenge_id"
    t.bigint "category_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["category_id"], name: "index_challenge_categories_on_category_id"
    t.index ["challenge_id"], name: "index_challenge_categories_on_challenge_id"
  end

  create_table "challenges", id: :serial, force: :cascade do |t|
    t.text "question"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.text "success_text"
    t.integer "difficulty", default: 1, null: false
    t.boolean "disabled", default: false, null: false
    t.string "challenge_type", default: "text", null: false
    t.string "image_file_name"
    t.string "image_content_type"
    t.integer "image_file_size"
    t.string "audio_file_name"
    t.string "audio_content_type"
    t.integer "audio_file_size"
    t.datetime "audio_updated_at"
    t.string "youtube"
    t.boolean "custom", default: false
    t.boolean "interior"
    t.bigint "area_id"
    t.index ["area_id"], name: "index_challenges_on_area_id"
    t.index ["custom"], name: "index_challenges_on_custom"
    t.index ["disabled"], name: "index_challenges_on_disabled"
    t.index ["interior"], name: "index_challenges_on_interior"
  end

  create_table "custom_traipse_locations", force: :cascade do |t|
    t.bigint "custom_traipse_id"
    t.bigint "location_id"
    t.integer "order"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["custom_traipse_id"], name: "index_custom_traipse_locations_on_custom_traipse_id"
    t.index ["location_id"], name: "index_custom_traipse_locations_on_location_id"
  end

  create_table "custom_traipses", force: :cascade do |t|
    t.string "name"
    t.string "description"
    t.bigint "area_id"
    t.bigint "user_id"
    t.boolean "shared"
    t.bigint "challenge_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["area_id"], name: "index_custom_traipses_on_area_id"
    t.index ["challenge_id"], name: "index_custom_traipses_on_challenge_id"
    t.index ["user_id"], name: "index_custom_traipses_on_user_id"
  end

  create_table "gallery_images", id: :serial, force: :cascade do |t|
    t.integer "location_id"
    t.string "image_file_name"
    t.string "image_content_type"
    t.integer "image_file_size"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.index ["location_id"], name: "index_gallery_images_on_location_id"
  end

  create_table "geofenced_notifications", force: :cascade do |t|
    t.bigint "area_id"
    t.bigint "location_id"
    t.string "title"
    t.string "body"
    t.string "url"
    t.integer "geofence", default: 75, null: false
    t.boolean "disabled", default: false
    t.datetime "start"
    t.datetime "end"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "image_file_name"
    t.string "image_content_type"
    t.integer "image_file_size"
    t.datetime "image_updated_at"
    t.index ["area_id"], name: "index_geofenced_notifications_on_area_id"
    t.index ["location_id"], name: "index_geofenced_notifications_on_location_id"
  end

  create_table "hints", id: :serial, force: :cascade do |t|
    t.integer "challenge_id"
    t.text "body"
    t.boolean "bonus", default: false
    t.datetime "created_at"
    t.datetime "updated_at"
    t.string "image_file_name"
    t.string "image_content_type"
    t.integer "image_file_size"
    t.integer "order", default: 99999
    t.string "audio_file_name"
    t.string "audio_content_type"
    t.integer "audio_file_size"
    t.datetime "audio_updated_at"
    t.string "youtube"
    t.index ["bonus"], name: "index_hints_on_bonus"
    t.index ["challenge_id"], name: "index_hints_on_challenge_id"
  end

  create_table "hints_users", id: :serial, force: :cascade do |t|
    t.integer "hint_id"
    t.integer "user_id"
    t.index ["hint_id"], name: "index_hints_users_on_hint_id"
    t.index ["user_id"], name: "index_hints_users_on_user_id"
  end

  create_table "location_challenges", force: :cascade do |t|
    t.bigint "location_id"
    t.bigint "challenge_id"
    t.bigint "tour_id"
    t.boolean "primary", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["challenge_id"], name: "index_location_challenges_on_challenge_id"
    t.index ["location_id"], name: "index_location_challenges_on_location_id"
    t.index ["tour_id"], name: "index_location_challenges_on_tour_id"
  end

  create_table "locations", id: :serial, force: :cascade do |t|
    t.float "lat"
    t.float "lng"
    t.string "address", limit: 255
    t.string "name", limit: 255
    t.text "description"
    t.text "notes"
    t.integer "tour_id"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.string "picture_file_name", limit: 255
    t.string "picture_content_type", limit: 255
    t.integer "picture_file_size"
    t.datetime "picture_updated_at"
    t.integer "position"
    t.string "twitter", limit: 255
    t.string "completed_picture_file_name", limit: 255
    t.string "completed_picture_content_type", limit: 255
    t.integer "completed_picture_file_size"
    t.datetime "completed_picture_updated_at"
    t.integer "user_id"
    t.boolean "disabled", default: false, null: false
    t.integer "reward_points", default: 0
    t.integer "geofence", default: 0
    t.string "audio_file_name"
    t.string "audio_content_type"
    t.integer "audio_file_size"
    t.datetime "audio_updated_at"
    t.string "youtube"
    t.boolean "user_created", default: false, null: false
    t.index ["disabled"], name: "index_locations_on_disabled"
    t.index ["lat"], name: "index_locations_on_lat"
    t.index ["lng"], name: "index_locations_on_lng"
    t.index ["tour_id"], name: "index_locations_on_tour_id"
    t.index ["user_id"], name: "index_locations_on_user_id"
  end

  create_table "locations_users", id: :serial, force: :cascade do |t|
    t.integer "location_id"
    t.integer "user_id"
    t.index ["location_id"], name: "index_locations_users_on_location_id"
    t.index ["user_id"], name: "index_locations_users_on_user_id"
  end

  create_table "push_notification_instances", force: :cascade do |t|
    t.bigint "push_notification_id"
    t.bigint "user_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "read"
    t.index ["push_notification_id"], name: "index_push_notification_instances_on_push_notification_id"
    t.index ["user_id"], name: "index_push_notification_instances_on_user_id"
  end

  create_table "push_notifications", force: :cascade do |t|
    t.bigint "area_id"
    t.string "title"
    t.string "body"
    t.string "url"
    t.integer "activity_threshold_days"
    t.boolean "disabled"
    t.datetime "sendat"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "image_file_name"
    t.string "image_content_type"
    t.integer "image_file_size"
    t.datetime "image_updated_at"
    t.datetime "pushedat"
    t.index ["area_id"], name: "index_push_notifications_on_area_id"
  end

  create_table "ratings", id: :serial, force: :cascade do |t|
    t.integer "rateable_id"
    t.string "rateable_type", limit: 255
    t.integer "user_id"
    t.integer "stars"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.index ["rateable_id", "rateable_type"], name: "index_ratings_on_rateable_id_and_rateable_type"
    t.index ["user_id"], name: "index_ratings_on_user_id"
  end

  create_table "social_shares", force: :cascade do |t|
    t.bigint "area_id"
    t.bigint "location_id"
    t.bigint "user_id"
    t.bigint "tour_id"
    t.integer "reward_points"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "custom_traipse_id"
    t.string "share_type"
    t.index ["area_id"], name: "index_social_shares_on_area_id"
    t.index ["custom_traipse_id"], name: "index_social_shares_on_custom_traipse_id"
    t.index ["location_id"], name: "index_social_shares_on_location_id"
    t.index ["tour_id"], name: "index_social_shares_on_tour_id"
    t.index ["user_id"], name: "index_social_shares_on_user_id"
  end

  create_table "solutions", id: :serial, force: :cascade do |t|
    t.integer "challenge_id"
    t.boolean "correct", default: true
    t.integer "order", default: 99999
    t.string "text"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.string "image_file_name"
    t.string "image_content_type"
    t.integer "image_file_size"
    t.index ["challenge_id"], name: "index_solutions_on_challenge_id"
  end

  create_table "tour_challenges", force: :cascade do |t|
    t.bigint "tour_id"
    t.bigint "challenge_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["challenge_id"], name: "index_tour_challenges_on_challenge_id"
    t.index ["tour_id"], name: "index_tour_challenges_on_tour_id"
  end

  create_table "tour_locations", id: :serial, force: :cascade do |t|
    t.integer "tour_id"
    t.integer "location_id"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer "order", default: 99999
    t.index ["location_id"], name: "index_tour_locations_on_location_id"
    t.index ["tour_id"], name: "index_tour_locations_on_tour_id"
  end

  create_table "tours", id: :serial, force: :cascade do |t|
    t.string "name", limit: 255
    t.text "description"
    t.float "duration"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.string "picture_file_name", limit: 255
    t.string "picture_content_type", limit: 255
    t.integer "picture_file_size"
    t.datetime "picture_updated_at"
    t.integer "area_id"
    t.string "twitter", limit: 255
    t.string "sponsor_splash_picture_file_name", limit: 255
    t.string "sponsor_splash_picture_content_type", limit: 255
    t.integer "sponsor_splash_picture_file_size"
    t.datetime "sponsor_splash_picture_updated_at"
    t.string "sponsor_picture_file_name", limit: 255
    t.string "sponsor_picture_content_type", limit: 255
    t.integer "sponsor_picture_file_size"
    t.datetime "sponsor_picture_updated_at"
    t.string "sponsor_text", limit: 255
    t.string "sponsor_bg_color", limit: 255
    t.string "sponsor_name", limit: 255
    t.string "sponsor_text_color", limit: 255
    t.integer "reward_points", default: 0
    t.string "sponsor_url"
    t.bigint "user_id"
    t.boolean "approved", default: false
    t.boolean "disabled", default: false
    t.boolean "user_created", default: false, null: false
    t.index ["user_id"], name: "index_tours_on_user_id"
  end

  create_table "tours_users", id: :serial, force: :cascade do |t|
    t.integer "tour_id"
    t.integer "user_id"
    t.index ["tour_id"], name: "index_tours_users_on_tour_id"
    t.index ["user_id"], name: "index_tours_users_on_user_id"
  end

  create_table "user_areas", id: :serial, force: :cascade do |t|
    t.integer "user_id"
    t.integer "area_id"
    t.integer "points"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer "reward_points", default: 0
    t.integer "reward_points_spent", default: 0
    t.index ["area_id"], name: "index_user_areas_on_area_id"
    t.index ["user_id"], name: "index_user_areas_on_user_id"
  end

  create_table "user_tours", id: :serial, force: :cascade do |t|
    t.integer "user_id"
    t.integer "tour_id"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.index ["tour_id"], name: "index_user_tours_on_tour_id"
    t.index ["user_id"], name: "index_user_tours_on_user_id"
  end

  create_table "users", id: :serial, force: :cascade do |t|
    t.string "email", limit: 255, default: "", null: false
    t.string "encrypted_password", limit: 255, default: "", null: false
    t.string "name", limit: 255
    t.string "reset_password_token", limit: 255
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.integer "sign_in_count", default: 0, null: false
    t.datetime "current_sign_in_at"
    t.datetime "last_sign_in_at"
    t.inet "current_sign_in_ip"
    t.inet "last_sign_in_ip"
    t.string "authentication_token", limit: 255
    t.datetime "created_at"
    t.datetime "updated_at"
    t.boolean "traipse_admin", default: false
    t.boolean "admin", default: false
    t.integer "total_points", default: 0
    t.string "provider", limit: 255
    t.string "uid", limit: 255
    t.string "device_token"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "challenge_categories", "categories"
  add_foreign_key "challenge_categories", "challenges"
  add_foreign_key "challenges", "areas"
  add_foreign_key "custom_traipse_locations", "custom_traipses"
  add_foreign_key "custom_traipse_locations", "locations"
  add_foreign_key "custom_traipses", "areas"
  add_foreign_key "custom_traipses", "challenges"
  add_foreign_key "custom_traipses", "users"
  add_foreign_key "geofenced_notifications", "areas"
  add_foreign_key "geofenced_notifications", "locations"
  add_foreign_key "push_notification_instances", "push_notifications"
  add_foreign_key "push_notification_instances", "users"
  add_foreign_key "push_notifications", "areas"
  add_foreign_key "social_shares", "areas"
  add_foreign_key "social_shares", "custom_traipses"
  add_foreign_key "social_shares", "locations"
  add_foreign_key "social_shares", "tours"
  add_foreign_key "social_shares", "users"
  add_foreign_key "tours", "users"
end
