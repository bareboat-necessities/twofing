OBJECTS = twofingemu.o gestures.o easing.o
LDLIBS += -lm -lpthread -lXtst -lXrandr -lX11 -lXi
CFLAGS ?= -Wall -O2
BINDIR = $(DESTDIR)/usr/bin
NAME = twofing

twofing: $(OBJECTS)
	$(CC) $(LDFLAGS) -o $(NAME) $(OBJECTS) $(LDLIBS)

%.o: %.c
	$(CC) $(CPPFLAGS) $(CFLAGS) -c $<

install:
	mkdir -p $(BINDIR)
	mkdir -p $(DESTDIR)/etc/udev/rules.d/
	install --mode=755 $(NAME) $(BINDIR)/
	for f in rules/*.rules; do cp $$f $(DESTDIR)/etc/udev/rules.d/; done

clean:
	rm -f *.o $(NAME)

uninstall:
	rm $(BINDIR)/$(NAME)
