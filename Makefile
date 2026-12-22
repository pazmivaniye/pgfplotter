PROJNAME := pgfplotter
CXXVER := 17
MINMACOSVER := 11.0

LIBNAME := $(shell echo $(PROJNAME) | sed 's/_//g' | tr '[:upper:]' '[:lower:]')
ifeq ($(OS), Windows_NT)
    OSPRETTY := Windows
    ifeq ($(MSYSTEM), UCRT64)
        CC := gcc
        CXX := g++
        LIBPATH := /ucrt64/lib
        INCLPATH := /ucrt64/include
    else ifeq ($(MSYSTEM), CLANG64)
        CC := clang
        CXX := clang++
        LIBPATH := /clang64/lib
        INCLPATH := /clang64/include
    else
        $(error Unsupported Windows environment)
    endif
else
    ifeq ($(shell uname -s), Darwin)
        OSPRETTY := macOS
        CC := clang
        CXX := clang++
    else
        OSPRETTY := Linux
        CC := gcc
        CXX := g++
    endif
    LIBPATH := /usr/local/lib
    INCLPATH := /usr/local/include
endif
OPTIM := 3
CFLAGS := -O$(OPTIM) -Wall -Wextra -Wno-missing-braces
ifeq ($(OSPRETTY), macOS)
    CFLAGS += -mmacosx-version-min=$(MINMACOSVER) -Wunguarded-availability
endif
CXXFLAGS := -std=c++$(CXXVER) $(CFLAGS) -Wold-style-cast
ifeq ($(CC), clang)
    CXXFLAGS += -Wno-string-plus-int
endif
ARFLAGS := -rcs

SRC := $(wildcard *.cpp)
ifeq ($(OSPRETTY), macOS)
    ARMOBJ := $(SRC:%.cpp=build/%_arm64.o)
    INTOBJ := $(SRC:%.cpp=build/%_x86_64.o)
else
    OBJ := $(SRC:%.cpp=build/%.o)
endif

print-% : ; @echo "$* = $($*)"

.PHONY: test
default: test

ifeq ($(OSPRETTY), macOS)
build/lib$(LIBNAME).a: build/lib$(LIBNAME)_arm64.a build/lib$(LIBNAME)_x86_64.a
	lipo -create -output $@ $^

build/lib$(LIBNAME)_arm64.a: $(ARMOBJ)
	$(RM) $@
	ar $(ARFLAGS) $@ $(ARMOBJ)

build/lib$(LIBNAME)_x86_64.a: $(INTOBJ)
	$(RM) $@
	ar $(ARFLAGS) $@ $(INTOBJ)
else
build/lib$(LIBNAME).a: $(OBJ)
	$(RM) $@
	ar $(ARFLAGS) $@ $(OBJ)
endif

install: $(PROJNAME) build/lib$(LIBNAME).a
	@[ -d $(INCLPATH) ] || \
	    { echo "mkdir -p $(INCLPATH)"; mkdir -p $(INCLPATH); }
	@cmp -s $(PROJNAME) $(INCLPATH)/$(PROJNAME) && \
	    echo "Nothing to do for $(INCLPATH)/$(PROJNAME)" || \
	    { echo "cp $(PROJNAME) $(INCLPATH)/"; \
	    cp $(PROJNAME) $(INCLPATH)/; }
	@[ -d $(LIBPATH) ] || \
	    { echo "mkdir -p $(LIBPATH)"; mkdir -p $(LIBPATH); }
	@cmp -s build/lib$(LIBNAME).a $(LIBPATH)/lib$(LIBNAME).a && \
	    echo "Nothing to do for $(LIBPATH)/lib$(LIBNAME).a" || \
	    { echo "cp build/lib$(LIBNAME).a $(LIBPATH)/"; \
	    cp build/lib$(LIBNAME).a $(LIBPATH)/; }

test: build/lib$(LIBNAME).a
	$(MAKE) -C test
	test/test

build/%_arm64.o: %.cpp | build
	$(CXX) -arch arm64 -c -o $@ $< $(CXXFLAGS)

build/%_x86_64.o: %.cpp | build
	$(CXX) -arch x86_64 -c -o $@ $< $(CXXFLAGS)

build/%.o: %.cpp | build
	$(CXX) $(CXXFLAGS) -c -o $@ $<

build:
	mkdir -p $@

clean:
	$(RM) -r build
	$(MAKE) -C test clean
