#!/usr/bin/env bash
# Remove the nightly search job. Data and results are left in place.
LABEL="com.cognexsys.vesuvius-search"
launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null && echo "Stopped the job." || echo "The job was not loaded."
rm -f "$HOME/Library/LaunchAgents/$LABEL.plist" && echo "Removed the schedule file."
