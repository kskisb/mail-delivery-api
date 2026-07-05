# frozen_string_literal: true

require 'rails_helper'

RSpec.describe AuthToken, type: :model do
  describe 'user association' do
    context 'when user is missing' do
      it 'is invalid' do
        auth_token = build(:auth_token, user: nil)
        auth_token.valid?
        expect(auth_token.errors[:user]).to be_present
      end
    end
  end

  describe 'token generation' do
    it 'generates a token on create' do
      auth_token = create(:auth_token)
      expect(auth_token.token).to be_present
    end

    it 'generates a different token for each record' do
      tokens = create_list(:auth_token, 2).map(&:token)
      expect(tokens.uniq.size).to eq(2)
    end
  end

  describe '.active' do
    it 'includes tokens that have not expired' do
      active = create(:auth_token)
      expect(AuthToken.active).to include(active)
    end

    it 'excludes expired tokens' do
      expired = create(:auth_token, :expired)
      expect(AuthToken.active).not_to include(expired)
    end
  end

  describe '#expired?' do
    context 'when expires_at is in the past' do
      it 'returns true' do
        expect(build(:auth_token, :expired).expired?).to be(true)
      end
    end

    context 'when expires_at is in the future' do
      it 'returns false' do
        expect(build(:auth_token).expired?).to be(false)
      end
    end
  end
end
