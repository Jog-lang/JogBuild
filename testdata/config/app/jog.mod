module config_app
version 0.1.0
kind executable
jog 0.0.1
targets windows linux macos

config debug release

libdir ./libdirs/common
libdir.debug ./libdirs/debug
libdir.release ./libdirs/release
