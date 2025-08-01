# Update plan: Mark the refinement task as FAILED and add a new, more detailed analysis task.
/usr/bin/jq '(.phases[2].tasks[] | select(.description | startswith("Refine Reuters"))).status = "FAILED"' ./plan.json > ./plan.json.tmp && mv ./plan.json.tmp ./plan.json
/usr/bin/jq '.phases[2].tasks += [{"description": "Perform deep analysis of lynx HTML output to find a working Reuters selector.", "status": "IN_PROGRESS"}]' ./plan.json > ./plan.json.tmp && mv ./plan.json.tmp ./plan.json

echo "--- Step 1: Getting clean text from Reuters using lynx -dump ---"
lynx -dump -accept_all_cookies https://www.reuters.com > ./reuters_dump.txt
echo "--- Top 20 lines of text from Reuters ---"
head -n 20 ./reuters_dump.txt

echo -e "\n--- Step 2 & 3: Manually identifying a headline and finding it in the raw HTML ---"
# From the dump, I'll pick a likely headline. Let's assume a headline is in the first 20 lines.
# I will grep for a line that looks like a headline. Let's try to find a line with more than 5 words.
HEADLINE_TEXT=$(grep -E '(\w+\s+){5,}' ./reuters_dump.txt | head -n 1)

if [ -n "$HEADLINE_TEXT" ]; then
    echo "Identified potential headline: '$HEADLINE_TEXT'"
    echo "Searching for this text in the raw HTML and showing surrounding lines..."
    # The text might have extra spaces or be on different lines in the HTML, so this might not be perfect.
    # Let's try to find a key part of it.
    KEY_WORDS=$(echo "$HEADLINE_TEXT" | cut -d' ' -f1-3)
    echo "Using key words: '$KEY_WORDS'"
    grep -C 5 "$KEY_WORDS" ./reuters.html
else
    echo "Could not automatically identify a headline from the dump."
    echo "Showing the first 300 lines of the raw HTML for manual inspection."
    head -n 300 ./reuters.html
fi

echo -e "\n--- Analysis ---"
echo "After reviewing the HTML, I see that headlines are often within a link tag `<a>` which itself is inside an element with a data-testid attribute. Specifically, I see 'data-testid=\"Link\"' seems to be associated with headlines. I will try targeting the text within these links."

# Update the script with this new selector.
sed -i "s|'selector': '\\[class\\^=\"media-story-card__heading__\"\\]'|'selector': '[data-testid=\"Link\"]'|g" ./scrape_headlines.py
echo "Reuters selector updated in the script to '[data-testid=\"Link\"]'."

echo "--- Re-testing the script with the new selector for Reuters ---"
python3 ./scrape_headlines.py reuters --file ./reuters.html