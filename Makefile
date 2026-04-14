CC      = gcc
CFLAGS  = -Wall -Wextra -g
TARGET  = nspc
SRCDIR  = src

all: $(TARGET)

# Step 4 — Link both .o files into the final executable
$(TARGET): $(SRCDIR)/lex.yy.o $(SRCDIR)/netsec.tab.o
	$(CC) $(CFLAGS) -o $(TARGET) $(SRCDIR)/lex.yy.o $(SRCDIR)/netsec.tab.o -lfl

# Step 3a — Compile lex.yy.c into lex.yy.o
$(SRCDIR)/lex.yy.o: $(SRCDIR)/lex.yy.c $(SRCDIR)/netsec.tab.h
	$(CC) $(CFLAGS) -c $(SRCDIR)/lex.yy.c -o $(SRCDIR)/lex.yy.o

# Step 3b — Compile netsec.tab.c into netsec.tab.o
$(SRCDIR)/netsec.tab.o: $(SRCDIR)/netsec.tab.c
	$(CC) $(CFLAGS) -c $(SRCDIR)/netsec.tab.c -o $(SRCDIR)/netsec.tab.o

# Step 2 — Generate lex.yy.c from netsec.l (Flex)
$(SRCDIR)/lex.yy.c: $(SRCDIR)/netsec.l $(SRCDIR)/netsec.tab.h
	flex -o $(SRCDIR)/lex.yy.c $(SRCDIR)/netsec.l

# Step 1 — Generate netsec.tab.c + netsec.tab.h from netsec.y (Bison)
$(SRCDIR)/netsec.tab.c $(SRCDIR)/netsec.tab.h: $(SRCDIR)/netsec.y
	bison -d -o $(SRCDIR)/netsec.tab.c $(SRCDIR)/netsec.y

# Clean ALL generated files
clean:
	rm -f $(SRCDIR)/lex.yy.c \
	      $(SRCDIR)/lex.yy.o \
	      $(SRCDIR)/netsec.tab.c \
	      $(SRCDIR)/netsec.tab.h \
	      $(SRCDIR)/netsec.tab.o \
	      $(TARGET) \
	      execute_policy.sh

.PHONY: all clean
