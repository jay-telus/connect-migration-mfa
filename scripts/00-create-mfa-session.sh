#!/usr/bin/env bash
set -euo pipefail

MFA_SERIAL="${MFA_SERIAL:-<paste your MFA serial ARN here>}"
REGION="${AWS_REGION:-eu-central-1}"
DURATION_SECONDS="${MFA_DURATION_SECONDS:-43200}"

read -p "Enter MFA code for ${MFA_SERIAL}: " TOKEN_CODE

CREDS=$(aws sts get-session-token \
  --profile default \
  --serial-number "$MFA_SERIAL" \
  --token-code "$TOKEN_CODE" \
  --duration-seconds "$DURATION_SECONDS")

ACCESS_KEY=$(echo "$CREDS" | jq -r '.Credentials.AccessKeyId')
SECRET_KEY=$(echo "$CREDS" | jq -r '.Credentials.SecretAccessKey')
SESSION_TOKEN=$(echo "$CREDS" | jq -r '.Credentials.SessionToken')
EXPIRATION=$(echo "$CREDS" | jq -r '.Credentials.Expiration')

aws configure set aws_access_key_id "$ACCESS_KEY" --profile mfa
aws configure set aws_secret_access_key "$SECRET_KEY" --profile mfa
aws configure set aws_session_token "$SESSION_TOKEN" --profile mfa
aws configure set region "$REGION" --profile mfa
aws configure set output json --profile mfa

echo ""
echo "MFA session profile created successfully."
echo "Profile: mfa"
echo "Expires: $EXPIRATION"
