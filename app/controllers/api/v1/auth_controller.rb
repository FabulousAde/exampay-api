module Api
  module V1
    class AuthController < ApplicationController
      before_action :authenticate!, only: :me

      def signup
        user = User.create!(
          name: params[:name],
          email: params[:email]&.downcase,
          password: params[:password],
          password_confirmation: params[:password_confirmation],
          role: "student"
        )

        render json: auth_payload(user), status: :created
      end

      def login
        user = User.find_by(email: params[:email]&.downcase)
        if user&.authenticate(params[:password])
          render json: auth_payload(user)
        else
          render json: { error: "Invalid email or password" }, status: :unauthorized
        end
      end

      def me
        render json: user_json(current_user)
      end

      private

      def auth_payload(user)
        { token: encode_token("user_id" => user.id), user: user_json(user) }
      end

      def user_json(user)
        {
          id: user.id,
          name: user.name,
          email: user.email,
          role: user.role
        }
      end
    end
  end
end
