require "test_helper"

class AttemptsTest < ActionDispatch::IntegrationTest
  setup do
    @jamb = ExamType.create!(name: "JAMB")
    @waec = ExamType.create!(name: "WAEC")
    @maths = Subject.create!(name: "Mathematics")

    @question_one, @right_one, @wrong_one = create_question(@jamb, "What is 2 + 2?", "4", "5")
    @question_two, @right_two, @wrong_two = create_question(@jamb, "What is 3 + 3?", "6", "7")

    @token = sign_up("student@example.com")
    @session_id = start_session(@token, @jamb)
  end

  test "a correct answer is marked correct and scores 100" do
    answer(@session_id, @question_one, @right_one)

    assert_response :created
    body = JSON.parse(response.body)
    assert_equal true, body["is_correct"]
    assert_equal 100, body["score"]
  end

  test "a wrong answer is marked incorrect and scores 0" do
    answer(@session_id, @question_one, @wrong_one)

    assert_response :created
    body = JSON.parse(response.body)
    assert_equal false, body["is_correct"]
    assert_equal 0, body["score"]
  end

  test "the score is the percentage of answered questions that are correct" do
    answer(@session_id, @question_one, @right_one)
    answer(@session_id, @question_two, @wrong_two)

    assert_equal 50, JSON.parse(response.body)["score"]
  end

  test "answering the same question again updates the attempt" do
    answer(@session_id, @question_one, @wrong_one)
    answer(@session_id, @question_one, @right_one)

    assert_equal 1, Attempt.count
    assert_equal 100, JSON.parse(response.body)["score"]
  end

  test "a question from a different exam type is rejected" do
    waec_question, waec_right, = create_question(@waec, "What is 5 + 5?", "10", "11")

    answer(@session_id, waec_question, waec_right)

    assert_response :unprocessable_entity
    assert_equal 0, Attempt.count
  end

  test "another user cannot answer into someone else's session" do
    other_token = sign_up("other@example.com")

    post "/api/v1/exam_sessions/#{@session_id}/attempts",
         params: { question_id: @question_one.id, question_option_id: @right_one.id },
         headers: auth(other_token),
         as: :json

    assert_response :not_found
    assert_equal 0, Attempt.count
  end

  test "answering without a token is rejected" do
    post "/api/v1/exam_sessions/#{@session_id}/attempts",
         params: { question_id: @question_one.id, question_option_id: @right_one.id },
         as: :json

    assert_response :unauthorized
    assert_equal 0, Attempt.count
  end

  test "finishing a session sets finished_at" do
    post "/api/v1/exam_sessions/#{@session_id}/attempts",
         params: { question_id: @question_one.id, question_option_id: @right_one.id, finished: true },
         headers: auth(@token),
         as: :json

    get "/api/v1/exam_sessions/#{@session_id}", headers: auth(@token)

    assert_response :ok
    assert JSON.parse(response.body)["finished_at"].present?
  end

  test "showing a session lists its attempts" do
    answer(@session_id, @question_one, @right_one)

    get "/api/v1/exam_sessions/#{@session_id}", headers: auth(@token)

    assert_response :ok
    body = JSON.parse(response.body)
    assert_equal "JAMB", body["exam_type"]
    assert_equal 1, body["attempts"].length
    assert_equal @question_one.id, body["attempts"].first["question_id"]
  end

  private

  def sign_up(email)
    post "/api/v1/signup",
         params: { name: "Student", email: email, password: "password123", password_confirmation: "password123" },
         as: :json
    JSON.parse(response.body)["token"]
  end

  def auth(token)
    { "Authorization" => "Bearer #{token}" }
  end

  def start_session(token, exam_type)
    post "/api/v1/exam_sessions",
         params: { exam_type_id: exam_type.id, subject_id: @maths.id, year: 2024 },
         headers: auth(token),
         as: :json
    JSON.parse(response.body)["id"]
  end

  def create_question(exam_type, body, correct_body, wrong_body)
    question = Question.create!(exam_type: exam_type, subject: @maths, year: 2024, body: body)
    right = question.question_options.create!(label: "A", body: correct_body, correct: true)
    wrong = question.question_options.create!(label: "B", body: wrong_body)
    [ question, right, wrong ]
  end

  def answer(session_id, question, option)
    post "/api/v1/exam_sessions/#{session_id}/attempts",
         params: { question_id: question.id, question_option_id: option.id },
         headers: auth(@token),
         as: :json
  end
end
