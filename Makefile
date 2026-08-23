.PHONY: all build run test clean

all: build

build:
	@./Scripts/build_app.sh

run:
	@./Scripts/run.sh

test:
	@swift test

clean:
	@rm -rf .build PersonalPomodoro.app
