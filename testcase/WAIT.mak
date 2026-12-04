# Check #7: Recognizing and ignore .WAIT (until implemented)
all: a .WAIT b

a:
	echo a
b:
	echo b
