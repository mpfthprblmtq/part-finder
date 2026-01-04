#!/bin/zsh

# load values from .env
if [[ -f .env ]]; then
  set -a
  source .env
  set +a
else
  echo "No .env file found, exiting!"
  exit
fi

# Function to display a spinner
spinner() {
    local spin='|/-\'  # Spinner characters
    while true; do
        for ((i = 1; i <= ${#spin}; i++)); do
            printf "\r[%s] $1" "${spin[$i]}"  # Print the spinner character
            sleep 0.1
        done
    done
}

print_banner() {
  echo ""
  echo "   _______  _______  _______ _________   _______ _________ _        ______   _______  _______ "
  echo "  (  ____ )(  ___  )(  ____ )\__   __/  (  ____ \\__   __/( (    /|(  __  \ (  ____ \(  ____ )"
  echo "  | (    )|| (   ) || (    )|   ) (     | (    \/   ) (   |  \  ( || (  \  )| (    \/| (    )|"
  echo "  | (____)|| (___) || (____)|   | |     | (__       | |   |   \ | || |   ) || (__    | (____)|"
  echo "  |  _____)|  ___  ||     __)   | |     |  __)      | |   | (\ \) || |   | ||  __)   |     __)"
  echo "  | (      | (   ) || (\ (      | |     | (         | |   | | \   || |   ) || (      | (\ (   "
  echo "  | )      | )   ( || ) \ \__   | |     | )      ___) (___| )  \  || (__/  )| (____/\| ) \ \__"
  echo "  |/       |/     \||/   \__/   )_(     |/       \_______/|/    )_)(______/ (_______/|/   \__/"
  echo ""
}

move_files() {
  # delete old version
  aws s3 rm "s3://$BUCKET" --recursive --profile "$AWS_PROFILE" --region "$AWS_REGION"
  # upload new version
  aws s3 cp "$LOCAL_DIR" "s3://$BUCKET" --recursive --profile "$AWS_PROFILE" --region "$AWS_REGION"
  # delete dist since I don't need it
  rm -r dist
}

invalidate_cache() {
  if [ -n "$CLOUDFRONT_DISTRIBUTION_ID" ]; then
    aws cloudfront create-invalidation \
      --distribution-id "$CLOUDFRONT_DISTRIBUTION_ID" \
      --paths "$INVALIDATE_PATH" \
      --profile "$AWS_PROFILE" \
      --region "$AWS_REGION"
  fi
}

handle_version() {
  # get version number from package.json
  currentVersion=$(grep -Eo '"version": *"[^"]+"' package.json | sed -E 's/.*"([0-9]+\.[0-9]+\.[0-9]+)".*/\1/')

  # show version number to see if we want to update
  echo "Current Version: $currentVersion"
  echo "Would you like to update the version?"
  printf "Enter the new version number, or hit Enter to use current version (x.x.x): "
  read -r newVersion

  # check if input is valid
  valid="^[0-9]+\.[0-9]+\.[0-9]+$"
  if [[ ! $newVersion =~ $valid && $newVersion != "" ]]; then
    echo "Invalid input, exiting!"
    exit
  fi

  # check to see if version is different, if it is, update package.json
  if [[ $currentVersion == "$newVersion" || $newVersion == "" ]]
  then
    echo "Keeping version $currentVersion!"
    newVersion=$currentVersion
  else
    # ask if we want to commit it to the project repo
    echo "Would you like to commit the version change? (y/n)"
    printf " : "
    read -r yn
    printf "Updating version in package.json..."
    sed -i '' "1,+5 s|$currentVersion|$newVersion|g" ./package.json
    echo "Done."
    if [[ $yn == "y" || $yn == "Y" ]]; then
      echo "Committing version update..."
      git add package.json
      git commit -m "Version update to $newVersion"
      git push
    else
      echo "Skipping version commit!"
    fi
  fi
  echo
}

clear
print_banner
handle_version

clear
print_banner

sleep 1
spinner "Building package..." &
SPINNER_PID=$!
npm run build > /dev/null 2>&1
BUILD_RESULT=$?
kill $SPINNER_PID
wait $SPINNER_PID 2>/dev/null  # Ensure the spinner process is fully cleaned up
if [[ BUILD_RESULT -eq 0 ]]; then
    printf "\r[✔] Building package...Done!\n"
else
    printf "\r[X] Building package...Failed!\n"
    exit
fi

sleep 1
spinner "Replacing package in S3..." &
SPINNER_PID=$!
move_files > /dev/null 2>&1
BUILD_RESULT=$?
kill $SPINNER_PID
wait $SPINNER_PID 2>/dev/null  # Ensure the spinner process is fully cleaned up
if [[ BUILD_RESULT -eq 0 ]]; then
    printf "\r[✔] Replacing package in S3...Done!\n"
else
    printf "\r[X] Replacing package in S3...Failed!\n"
    exit
fi

sleep 1
spinner "Invalidating cache..." &
SPINNER_PID=$!
invalidate_cache > /dev/null 2>&1
BUILD_RESULT=$?
kill $SPINNER_PID
wait $SPINNER_PID 2>/dev/null  # Ensure the spinner process is fully cleaned up
if [[ BUILD_RESULT -eq 0 ]]; then
    printf "\r[✔] Invalidating cache...Done!\n"
else
    printf "\r[X] Invalidating cache...Failed!\n"
    exit
fi

echo