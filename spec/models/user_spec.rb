# frozen_string_literal: true

require 'rails_helper'

RSpec.describe User, type: :model do
  let(:email) { 'user@example.com' }
  let(:password) { 'password' }
  let(:user) { build(:user, email:, password:) }

  describe 'email validation' do
    context 'when blank' do
      let(:email) { '' }

      it 'is invalid' do
        user.valid?
        expect(user.errors[:email]).to be_present
      end
    end

    context 'when format is invalid' do
      let(:email) { 'invalid_email' }

      it 'is invalid' do
        user.valid?
        expect(user.errors[:email]).to include('is invalid')
      end
    end

    context 'when already taken' do
      before do
        create(:user, email:)
      end

      it 'is invalid' do
        user.valid?
        expect(user.errors[:email]).to include('has already been taken')
      end
    end
  end

  describe 'password validation' do
    context 'when shorter than 8 characters' do
      let(:password) { 'invalid' }

      it 'is invalid' do
        user.valid?
        expect(user.errors[:password]).to include('is too short (minimum is 8 characters)')
      end
    end
  end

  describe 'email normalization' do
    let(:email) { '   USER@EXAMPLE.COM  ' }

    it 'strips surrounding whitespace and downcases' do
      expect(user.email).to eq('user@example.com')
    end
  end

  describe '#authenticate' do
    context 'with correct password' do
      it 'returns the user' do
        expect(user.authenticate(password)).to eq(user)
      end
    end

    context 'with wrong password' do
      it 'returns false' do
        expect(user.authenticate('wrong-password')).to be(false)
      end
    end
  end

  describe 'association with auth_tokens' do
    let(:user) { create(:user) }

    before { create(:auth_token, user:) }

    it 'destroys dependent auth_tokens when the user is destroyed' do
      expect { user.destroy }.to change(AuthToken, :count).by(-1)
    end
  end
end
