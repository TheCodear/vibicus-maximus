# Vibicus Maximus

This repository holds configuration, setup, code, etc. needed and currently useful to run agentic AI in a terminal.
Currently, it is a small setup for running the self-adaptive agent framework [pi](https://pi.dev).

## Setup

Run the following steps, make sure to use a file for `<shell-rc-file>` which is sourced for every new shell session:

```
./setup.sh <shell-rc-file>
```

Now, you can build the pi dockerfile:

```
./build.sh
```

And now you're ready to go!

```
vipi
```

If you need to adjust anything, adding extensions, skills, changing the system prompt, etc, this is all easily possible with `pi` itself - just ask it, and since we've configured a config dir for pi that sits in your user home, these changes are persistent across the sessions!

