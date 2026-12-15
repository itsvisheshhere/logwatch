# LogWatch

Follow a log file and print lines containing uppercase `WARN` or `ERROR`. The watcher checks the last ten lines and then waits for new entries.

Run `./logwatch.sh test.log`. From a second terminal, try `echo 'WARN disk space low' >> test.log`. Press Ctrl+C to stop.

## Optional webhook

Set `LOGWATCH_WEBHOOK_URL` to a trusted endpoint that accepts JSON with a `content` field. This sends the entire matching line, so review logs for sensitive data first. Delivery requires curl and Python 3. Leave the variable unset for local alerts only.

## Compress old logs

`./logwatch.sh --rotate ./logs` recursively replaces regular .log files matching find's `-mtime +7` with gzip archives. Omitting the directory selects the current directory. Use a directory of inactive logs.
