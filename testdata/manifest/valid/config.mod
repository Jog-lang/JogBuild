# build configurations
module game
version 0.3.0
kind executable
jog 0.0.1

config debug release

link m
link.debug debuglib
link.release releaselib
libdir ./vendor/lib
libdir.debug ./lib-debug
libdir.release ./lib-release
