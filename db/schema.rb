# encoding: UTF-8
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

ActiveRecord::Schema.define(version: 20170719143000) do

  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "answers", force: true do |t|
    t.integer  "user_id"
    t.integer  "challenge_id"
    t.text     "body"
    t.boolean  "correct"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  add_index "answers", ["challenge_id"], name: "index_answers_on_challenge_id", using: :btree
  add_index "answers", ["correct"], name: "index_answers_on_correct", using: :btree
  add_index "answers", ["user_id"], name: "index_answers_on_user_id", using: :btree

  create_table "area_locations", force: true do |t|
    t.integer  "area_id"
    t.integer  "location_id"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  add_index "area_locations", ["area_id"], name: "index_area_locations_on_area_id", using: :btree
  add_index "area_locations", ["location_id"], name: "index_area_locations_on_location_id", using: :btree

  create_table "areas", force: true do |t|
    t.string   "name"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.float    "lat"
    t.float    "lng"
    t.float    "radius_miles"
  end

  create_table "availabilities", force: true do |t|
    t.time     "start_time"
    t.time     "end_time"
    t.integer  "week_day"
    t.integer  "location_id"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  add_index "availabilities", ["location_id"], name: "index_availabilities_on_location_id", using: :btree

  create_table "challenges", force: true do |t|
    t.integer  "tour_id"
    t.integer  "location_id"
    t.text     "question"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.text     "success_text"
    t.integer  "difficulty"
    t.boolean  "disabled",     default: false, null: false
  end

  add_index "challenges", ["disabled"], name: "index_challenges_on_disabled", using: :btree
  add_index "challenges", ["location_id"], name: "index_challenges_on_location_id", using: :btree
  add_index "challenges", ["tour_id"], name: "index_challenges_on_tour_id", using: :btree

  create_table "gallery_images", force: true do |t|
    t.integer  "location_id"
    t.string   "image_file_name"
    t.string   "image_content_type"
    t.integer  "image_file_size"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  add_index "gallery_images", ["location_id"], name: "index_gallery_images_on_location_id", using: :btree

  create_table "hints", force: true do |t|
    t.integer  "challenge_id"
    t.text     "body"
    t.boolean  "bonus",              default: false
    t.datetime "created_at"
    t.datetime "updated_at"
    t.string   "image_file_name"
    t.string   "image_content_type"
    t.integer  "image_file_size"
    t.integer  "order",              default: 99999
  end

  add_index "hints", ["bonus"], name: "index_hints_on_bonus", using: :btree
  add_index "hints", ["challenge_id"], name: "index_hints_on_challenge_id", using: :btree

  create_table "hints_users", force: true do |t|
    t.integer "hint_id"
    t.integer "user_id"
  end

  add_index "hints_users", ["hint_id"], name: "index_hints_users_on_hint_id", using: :btree
  add_index "hints_users", ["user_id"], name: "index_hints_users_on_user_id", using: :btree

  create_table "locations", force: true do |t|
    t.float    "lat"
    t.float    "lng"
    t.string   "address"
    t.string   "name"
    t.text     "description"
    t.text     "notes"
    t.integer  "difficulty"
    t.integer  "tour_id"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.string   "picture_file_name"
    t.string   "picture_content_type"
    t.integer  "picture_file_size"
    t.datetime "picture_updated_at"
    t.boolean  "start",                          default: false
    t.integer  "position"
    t.string   "twitter"
    t.string   "completed_picture_file_name"
    t.string   "completed_picture_content_type"
    t.integer  "completed_picture_file_size"
    t.datetime "completed_picture_updated_at"
    t.integer  "user_id"
    t.boolean  "approved",                       default: false
    t.boolean  "disabled",                       default: false, null: false
  end

  add_index "locations", ["approved"], name: "index_locations_on_approved", using: :btree
  add_index "locations", ["disabled"], name: "index_locations_on_disabled", using: :btree
  add_index "locations", ["lat"], name: "index_locations_on_lat", using: :btree
  add_index "locations", ["lng"], name: "index_locations_on_lng", using: :btree
  add_index "locations", ["start"], name: "index_locations_on_start", using: :btree
  add_index "locations", ["tour_id"], name: "index_locations_on_tour_id", using: :btree
  add_index "locations", ["user_id"], name: "index_locations_on_user_id", using: :btree

  create_table "locations_users", force: true do |t|
    t.integer "location_id"
    t.integer "user_id"
  end

  add_index "locations_users", ["location_id"], name: "index_locations_users_on_location_id", using: :btree
  add_index "locations_users", ["user_id"], name: "index_locations_users_on_user_id", using: :btree

  create_table "ratings", force: true do |t|
    t.integer  "rateable_id"
    t.string   "rateable_type"
    t.integer  "user_id"
    t.integer  "stars"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  add_index "ratings", ["rateable_id", "rateable_type"], name: "index_ratings_on_rateable_id_and_rateable_type", using: :btree
  add_index "ratings", ["user_id"], name: "index_ratings_on_user_id", using: :btree

  create_table "solutions", force: true do |t|
    t.integer  "challenge_id"
    t.boolean  "correct",            default: true
    t.integer  "order",              default: 99999
    t.string   "text"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.string   "image_file_name"
    t.string   "image_content_type"
    t.integer  "image_file_size"
  end

  add_index "solutions", ["challenge_id"], name: "index_solutions_on_challenge_id", using: :btree

  create_table "tour_locations", force: true do |t|
    t.integer  "tour_id"
    t.integer  "location_id"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer  "order",       default: 99999
  end

  add_index "tour_locations", ["location_id"], name: "index_tour_locations_on_location_id", using: :btree
  add_index "tour_locations", ["tour_id"], name: "index_tour_locations_on_tour_id", using: :btree

  create_table "tours", force: true do |t|
    t.string   "name"
    t.text     "description"
    t.float    "duration"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.string   "picture_file_name"
    t.string   "picture_content_type"
    t.integer  "picture_file_size"
    t.datetime "picture_updated_at"
    t.boolean  "active",                              default: true
    t.integer  "start"
    t.integer  "area_id"
    t.string   "twitter"
    t.string   "sponsor_splash_picture_file_name"
    t.string   "sponsor_splash_picture_content_type"
    t.integer  "sponsor_splash_picture_file_size"
    t.datetime "sponsor_splash_picture_updated_at"
    t.string   "sponsor_picture_file_name"
    t.string   "sponsor_picture_content_type"
    t.integer  "sponsor_picture_file_size"
    t.datetime "sponsor_picture_updated_at"
    t.string   "sponsor_text"
    t.string   "sponsor_bg_color"
    t.string   "sponsor_name"
    t.string   "sponsor_text_color"
  end

  add_index "tours", ["active"], name: "index_tours_on_active", using: :btree

  create_table "tours_users", force: true do |t|
    t.integer "tour_id"
    t.integer "user_id"
  end

  add_index "tours_users", ["tour_id"], name: "index_tours_users_on_tour_id", using: :btree
  add_index "tours_users", ["user_id"], name: "index_tours_users_on_user_id", using: :btree

  create_table "user_areas", force: true do |t|
    t.integer  "user_id"
    t.integer  "area_id"
    t.integer  "points"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  add_index "user_areas", ["area_id"], name: "index_user_areas_on_area_id", using: :btree
  add_index "user_areas", ["user_id"], name: "index_user_areas_on_user_id", using: :btree

  create_table "user_tours", force: true do |t|
    t.integer  "user_id"
    t.integer  "tour_id"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  add_index "user_tours", ["tour_id"], name: "index_user_tours_on_tour_id", using: :btree
  add_index "user_tours", ["user_id"], name: "index_user_tours_on_user_id", using: :btree

  create_table "users", force: true do |t|
    t.string   "email",                  default: "",    null: false
    t.string   "encrypted_password",     default: "",    null: false
    t.string   "name"
    t.string   "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.integer  "sign_in_count",          default: 0,     null: false
    t.datetime "current_sign_in_at"
    t.datetime "last_sign_in_at"
    t.inet     "current_sign_in_ip"
    t.inet     "last_sign_in_ip"
    t.string   "authentication_token"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.boolean  "traipse_admin",          default: false
    t.boolean  "admin",                  default: false
    t.integer  "total_points",           default: 0
    t.string   "provider"
    t.string   "uid"
  end

  add_index "users", ["email"], name: "index_users_on_email", unique: true, using: :btree
  add_index "users", ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true, using: :btree

end
