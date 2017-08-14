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

ActiveRecord::Schema.define(version: 20170720125939) do

  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "answers", force: :cascade do |t|
    t.integer  "user_id"
    t.integer  "challenge_id"
    t.text     "body"
    t.boolean  "correct"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer  "solution_id"
    t.index ["challenge_id"], name: "index_answers_on_challenge_id", using: :btree
    t.index ["correct"], name: "index_answers_on_correct", using: :btree
    t.index ["solution_id"], name: "index_answers_on_solution_id", using: :btree
    t.index ["user_id"], name: "index_answers_on_user_id", using: :btree
  end

  create_table "area_locations", force: :cascade do |t|
    t.integer  "area_id"
    t.integer  "location_id"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.index ["area_id"], name: "index_area_locations_on_area_id", using: :btree
    t.index ["location_id"], name: "index_area_locations_on_location_id", using: :btree
  end

  create_table "areas", force: :cascade do |t|
    t.string   "name",         limit: 255
    t.datetime "created_at"
    t.datetime "updated_at"
    t.float    "lat"
    t.float    "lng"
    t.float    "radius_miles"
    t.integer  "last_edit",                default: 0
  end

  create_table "availabilities", force: :cascade do |t|
    t.time     "start_time"
    t.time     "end_time"
    t.integer  "week_day"
    t.integer  "location_id"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.index ["location_id"], name: "index_availabilities_on_location_id", using: :btree
  end

# Could not dump table "challenges" because of following StandardError
#   Unknown type 'challenge_type' for column 'challenge_type'

  create_table "gallery_images", force: :cascade do |t|
    t.integer  "location_id"
    t.string   "image_file_name",    limit: 255
    t.string   "image_content_type", limit: 255
    t.integer  "image_file_size"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.index ["location_id"], name: "index_gallery_images_on_location_id", using: :btree
  end

  create_table "hints", force: :cascade do |t|
    t.integer  "challenge_id"
    t.text     "body"
    t.boolean  "bonus",                          default: false
    t.datetime "created_at"
    t.datetime "updated_at"
    t.string   "image_file_name",    limit: 255
    t.string   "image_content_type", limit: 255
    t.integer  "image_file_size"
    t.integer  "order",                          default: 99999
    t.index ["bonus"], name: "index_hints_on_bonus", using: :btree
    t.index ["challenge_id"], name: "index_hints_on_challenge_id", using: :btree
  end

  create_table "hints_users", force: :cascade do |t|
    t.integer "hint_id"
    t.integer "user_id"
    t.index ["hint_id"], name: "index_hints_users_on_hint_id", using: :btree
    t.index ["user_id"], name: "index_hints_users_on_user_id", using: :btree
  end

  create_table "locations", force: :cascade do |t|
    t.float    "lat"
    t.float    "lng"
    t.string   "address",                        limit: 255
    t.string   "name",                           limit: 255
    t.text     "description"
    t.text     "notes"
    t.integer  "difficulty"
    t.integer  "tour_id"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.string   "picture_file_name",              limit: 255
    t.string   "picture_content_type",           limit: 255
    t.integer  "picture_file_size"
    t.datetime "picture_updated_at"
    t.boolean  "start",                                      default: false
    t.integer  "position"
    t.string   "twitter",                        limit: 255
    t.string   "completed_picture_file_name",    limit: 255
    t.string   "completed_picture_content_type", limit: 255
    t.integer  "completed_picture_file_size"
    t.datetime "completed_picture_updated_at"
    t.integer  "user_id"
    t.boolean  "approved",                                   default: false
    t.boolean  "disabled",                                   default: false, null: false
    t.index ["approved"], name: "index_locations_on_approved", using: :btree
    t.index ["disabled"], name: "index_locations_on_disabled", using: :btree
    t.index ["lat"], name: "index_locations_on_lat", using: :btree
    t.index ["lng"], name: "index_locations_on_lng", using: :btree
    t.index ["start"], name: "index_locations_on_start", using: :btree
    t.index ["tour_id"], name: "index_locations_on_tour_id", using: :btree
    t.index ["user_id"], name: "index_locations_on_user_id", using: :btree
  end

  create_table "locations_users", force: :cascade do |t|
    t.integer "location_id"
    t.integer "user_id"
    t.index ["location_id"], name: "index_locations_users_on_location_id", using: :btree
    t.index ["user_id"], name: "index_locations_users_on_user_id", using: :btree
  end

  create_table "ratings", force: :cascade do |t|
    t.integer  "rateable_id"
    t.string   "rateable_type", limit: 255
    t.integer  "user_id"
    t.integer  "stars"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.index ["rateable_id", "rateable_type"], name: "index_ratings_on_rateable_id_and_rateable_type", using: :btree
    t.index ["user_id"], name: "index_ratings_on_user_id", using: :btree
  end

  create_table "solutions", force: :cascade do |t|
    t.integer  "challenge_id"
    t.boolean  "correct",                        default: true
    t.integer  "order",                          default: 99999
    t.string   "text",               limit: 255
    t.datetime "created_at"
    t.datetime "updated_at"
    t.string   "image_file_name",    limit: 255
    t.string   "image_content_type", limit: 255
    t.integer  "image_file_size"
    t.index ["challenge_id"], name: "index_solutions_on_challenge_id", using: :btree
  end

  create_table "tour_locations", force: :cascade do |t|
    t.integer  "tour_id"
    t.integer  "location_id"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer  "order",       default: 99999
    t.index ["location_id"], name: "index_tour_locations_on_location_id", using: :btree
    t.index ["tour_id"], name: "index_tour_locations_on_tour_id", using: :btree
  end

  create_table "tours", force: :cascade do |t|
    t.string   "name",                                limit: 255
    t.text     "description"
    t.float    "duration"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.string   "picture_file_name",                   limit: 255
    t.string   "picture_content_type",                limit: 255
    t.integer  "picture_file_size"
    t.datetime "picture_updated_at"
    t.boolean  "active",                                          default: true
    t.integer  "start"
    t.integer  "area_id"
    t.string   "twitter",                             limit: 255
    t.string   "sponsor_splash_picture_file_name",    limit: 255
    t.string   "sponsor_splash_picture_content_type", limit: 255
    t.integer  "sponsor_splash_picture_file_size"
    t.datetime "sponsor_splash_picture_updated_at"
    t.string   "sponsor_picture_file_name",           limit: 255
    t.string   "sponsor_picture_content_type",        limit: 255
    t.integer  "sponsor_picture_file_size"
    t.datetime "sponsor_picture_updated_at"
    t.string   "sponsor_text",                        limit: 255
    t.string   "sponsor_bg_color",                    limit: 255
    t.string   "sponsor_name",                        limit: 255
    t.string   "sponsor_text_color",                  limit: 255
    t.index ["active"], name: "index_tours_on_active", using: :btree
  end

  create_table "tours_users", force: :cascade do |t|
    t.integer "tour_id"
    t.integer "user_id"
    t.index ["tour_id"], name: "index_tours_users_on_tour_id", using: :btree
    t.index ["user_id"], name: "index_tours_users_on_user_id", using: :btree
  end

  create_table "user_areas", force: :cascade do |t|
    t.integer  "user_id"
    t.integer  "area_id"
    t.integer  "points"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.index ["area_id"], name: "index_user_areas_on_area_id", using: :btree
    t.index ["user_id"], name: "index_user_areas_on_user_id", using: :btree
  end

  create_table "user_tours", force: :cascade do |t|
    t.integer  "user_id"
    t.integer  "tour_id"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.index ["tour_id"], name: "index_user_tours_on_tour_id", using: :btree
    t.index ["user_id"], name: "index_user_tours_on_user_id", using: :btree
  end

  create_table "users", force: :cascade do |t|
    t.string   "email",                  limit: 255, default: "",    null: false
    t.string   "encrypted_password",     limit: 255, default: "",    null: false
    t.string   "name",                   limit: 255
    t.string   "reset_password_token",   limit: 255
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.integer  "sign_in_count",                      default: 0,     null: false
    t.datetime "current_sign_in_at"
    t.datetime "last_sign_in_at"
    t.inet     "current_sign_in_ip"
    t.inet     "last_sign_in_ip"
    t.string   "authentication_token",   limit: 255
    t.datetime "created_at"
    t.datetime "updated_at"
    t.boolean  "traipse_admin",                      default: false
    t.boolean  "admin",                              default: false
    t.integer  "total_points",                       default: 0
    t.string   "provider",               limit: 255
    t.string   "uid",                    limit: 255
    t.index ["email"], name: "index_users_on_email", unique: true, using: :btree
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true, using: :btree
  end

end
