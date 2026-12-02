#!/usr/bin/env bash
# Author: arushi | Roll No: 2601730222

if [ "$#" -lt 1 ]; then
    echo "Usage: ./API/fetch_github.sh <github_username>"
    exit 1
fi

if ! command -v curl >/dev/null 2>&1 || ! command -v jq >/dev/null 2>&1; then
    echo "Error: Both curl and jq are required."
    exit 1
fi

USERNAME="$1"
URL="https://api.github.com/users/${USERNAME}"
OUT_FILE="API/github_response.json"

HTTP_STATUS=$(curl -sS -w "%{http_code}" -H "Accept: application/vnd.github+json" -H "User-Agent: DeveloperPortfolio-Script" -o "$OUT_FILE" "$URL")
CURL_EXIT=$?

if [ "$CURL_EXIT" -ne 0 ]; then
    echo "Error: Failed to connect to GitHub API (curl exit code: $CURL_EXIT)."
    exit 1
fi

if [ "$HTTP_STATUS" -eq 404 ]; then
    echo "Error: GitHub user '$USERNAME' not found (HTTP 404)."
    exit 1
elif [ "$HTTP_STATUS" -lt 200 ] || [ "$HTTP_STATUS" -ge 300 ]; then
    MSG=$(jq -r '.message // "Unexpected API error"' "$OUT_FILE" 2>/dev/null)
    echo "Error: GitHub API request failed (HTTP $HTTP_STATUS): $MSG"
    exit 1
fi

if ! jq empty "$OUT_FILE" >/dev/null 2>&1; then
    echo "Error: Invalid JSON received from GitHub API."
    exit 1
fi

jq -r '
  "Name: " + (.name // "N/A") +
  "\nPublic Repos: " + (.public_repos | tostring) +
  "\nFollowers: " + (.followers | tostring) +
  "\nFollowing: " + (.following | tostring) +
  "\nLocation: " + (.location // "N/A")
' "$OUT_FILE"
