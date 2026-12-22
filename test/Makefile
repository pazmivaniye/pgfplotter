CXXVER := 17
MINMACOSVER := 11.0

ifeq ($(OS), Windows_NT)
    OSPRETTY := Windows
    ifeq ($(MSYSTEM), UCRT64)
        CC := gcc
        CXX := g++
        LIBPATH := /ucrt64/lib
    else ifeq ($(MSYSTEM), CLANG64)
        CC := clang
        CXX := clang++
        LIBPATH := /clang64/lib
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
CXXFLAGS := -std=c++$(CXXVER) -O3 -Wall -Wextra -Wno-missing-braces \
    -Wold-style-cast
ifeq ($(OSPRETTY), macOS)
    CXXFLAGS += -mmacosx-version-min=$(MINMACOSVER) -Wunguarded-availability
endif
ifeq ($(CC), clang)
    CXXFLAGS += -Wno-string-plus-int
endif
CXXFLAGS += -I..
LDLIBS := ../build/libpgfplotter.a

SRC := $(wildcard *.cpp)
ifeq ($(OSPRETTY), macOS)
    ARMOBJ := $(SRC:%.cpp=build/%_arm64.o)
    INTOBJ := $(SRC:%.cpp=build/%_x86_64.o)
else
    OBJ := $(SRC:%.cpp=build/%.o)
endif

print-% : ; @echo $* = $($*)

ifeq ($(OSPRETTY), macOS)
.PHONY: build/test_arm64 build/test_x86_64
test: build/test_arm64 build/test_x86_64
	lipo -create -output $@ $^

build/test_arm64: $(ARMOBJ)
	$(CXX) -arch arm64 $(CXXFLAGS) -o $@ $(ARMOBJ) $(LDFLAGS) $(LDLIBS)

build/test_x86_64: $(INTOBJ)
	$(CXX) -arch x86_64 $(CXXFLAGS) -o $@ $(INTOBJ) $(LDFLAGS) $(LDLIBS)
else
.PHONY: test
test: $(OBJ)
	$(CXX) $(CXXFLAGS) -o $@ $(OBJ) $(LDFLAGS) $(LDLIBS)
endif

build/%_arm64.o: %.cpp | build
	$(CXX) -arch arm64 $(CXXFLAGS) -c -o $@ $<

build/%_x86_64.o: %.cpp | build
	$(CXX) -arch x86_64 $(CXXFLAGS) -c -o $@ $<

build/%.o: %.cpp | build
	$(CXX) $(CXXFLAGS) -c -o $@ $<

build:
	mkdir -p $@

clean:
	$(RM) -r test build output
