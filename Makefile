#---------------------------------------------------------------------------------
.SUFFIXES:
#---------------------------------------------------------------------------------

ifeq ($(strip $(DEVKITPRO)),)
$(error "Please set DEVKITPRO in your environment. export DEVKITPRO=<path to>/devkitpro")
endif

TOPDIR ?= $(CURDIR)
# make SWITCH2=1 builds for the Switch 2 (kaiHEN homebrew) with the ounce-devkit's libounce
ifeq ($(SWITCH2),1)
include $(DEVKITPRO)/libounce/switch2_rules
else
include $(DEVKITPRO)/libnx/switch_rules
endif

#---------------------------------------------------------------------------------
TARGET		:=	$(notdir $(CURDIR))
APP_TITLE	:=	Swordigo
APP_AUTHOR	:=	naga
APP_VERSION	:=	1.0.3
BUILD		:=	build
SOURCES		:=	source
DATA		:=	data
INCLUDES	:=	include

ifeq ($(SWITCH2),1)
TARGET		:=	$(TARGET)2
BUILD		:=	build_switch2
endif

#---------------------------------------------------------------------------------
# options for code generation
#---------------------------------------------------------------------------------
ifeq ($(SWITCH2),1)
ARCH	:=	$(SWITCH2_CPU) -mtp=soft -fPIE
else
ARCH	:=	-march=armv8-a+crc+crypto -mtune=cortex-a57 -mtp=soft -fPIE
endif

CFLAGS	:=	-g -Wall -O2 -ffunction-sections \
			$(ARCH) $(DEFINES)

CFLAGS	+=	$(INCLUDE) -D__SWITCH__

CXXFLAGS	:= $(CFLAGS)

ASFLAGS	:=	-g $(ARCH)
LDFLAGS	=	-specs=$(LIBNX)/switch.specs -g $(ARCH) -Wl,-Map,$(notdir $*.map)

# GLES1 (libGLESv1_CM) for the fixed-function renderer, mesa/nouveau for EGL,
# native openal-soft for sound, mpg123 to decode the .mp3 music. SDL2 is
# openal-soft's audio backend on Switch.
ifneq ($(SWITCH2),1)
# Publish all EGL presentation paths, including guest import tables.
LDFLAGS += -Wl,--wrap=eglSwapBuffers,--wrap=eglGetProcAddress,--wrap=__libnx_exit
endif

LIBS	:= -lGLESv1_CM -lEGL -lglapi -ldrm_nouveau \
			-lopenal -lmpg123 -lSDL2 -lz \
			-lnx -lm

ifeq ($(SWITCH2),1)
# Switch 2: Mesa's Switch 2 SDK (mesa-26.2.7-switch2-horizon-sdk, installed in
# portlibs/switch2 or given as SWITCH2_MESA), whose libEGL also holds the GL and
# GLES entry points, and kaiHEN's code mapping (libkaihen)
SWITCH2_MESA	?=	$(PORTLIBS_SWITCH2)
ifneq ($(MAKECMDGOALS),clean)
ifeq ($(wildcard $(SWITCH2_MESA)/lib/libmesa_egl.a),)
$(error "No Switch 2 Mesa SDK in $(SWITCH2_MESA): install mesa-26.2.7-switch2-horizon-sdk there or set SWITCH2_MESA")
endif
endif
CPPFLAGS	:=	-I$(SWITCH2_MESA)/include $(CPPFLAGS)
OVERLAY_LIBPATHS	:=	-L$(SWITCH2_MESA)/lib $(OVERLAY_LIBPATHS)
LIBS	:=	-lkaihen $(filter-out -lGLESv1_CM,$(LIBS))
LDFLAGS	+=	-Wl,--wrap=hidInitializeKeyboard,--wrap=hidInitializeMouse,--wrap=hidInitializeTouchScreen \
			-Wl,--wrap=__libnx_exit,--wrap=__nx_exit
endif

#---------------------------------------------------------------------------------
# list of directories containing libraries, this must be the top level containing
# include and lib
#---------------------------------------------------------------------------------
LIBDIRS	:= $(PORTLIBS) $(LIBNX)


#---------------------------------------------------------------------------------
ifneq ($(BUILD),$(notdir $(CURDIR)))
#---------------------------------------------------------------------------------

export OUTPUT	:=	$(CURDIR)/$(TARGET)
export TOPDIR	:=	$(CURDIR)

export VPATH	:=	$(foreach dir,$(SOURCES),$(CURDIR)/$(dir)) \
			$(foreach dir,$(DATA),$(CURDIR)/$(dir))

export DEPSDIR	:=	$(CURDIR)/$(BUILD)

CFILES		:=	$(foreach dir,$(SOURCES),$(notdir $(wildcard $(dir)/*.c)))
CPPFILES	:=	$(foreach dir,$(SOURCES),$(notdir $(wildcard $(dir)/*.cpp)))
SFILES		:=	$(foreach dir,$(SOURCES),$(notdir $(wildcard $(dir)/*.s)))
BINFILES	:=	$(foreach dir,$(DATA),$(notdir $(wildcard $(dir)/*.*)))

#---------------------------------------------------------------------------------
# always link with CXX: mesa's libEGL/libglapi are C++ and pull in libstdc++
# (operator new/delete, std::__throw_*) even though our own sources are C
#---------------------------------------------------------------------------------
export LD	:=	$(CXX)

export OFILES_BIN	:=	$(addsuffix .o,$(BINFILES))
export OFILES_SRC	:=	$(CPPFILES:.cpp=.o) $(CFILES:.c=.o) $(SFILES:.s=.o)
export OFILES 	:=	$(OFILES_BIN) $(OFILES_SRC)
export HFILES_BIN	:=	$(addsuffix .h,$(subst .,_,$(BINFILES)))

export INCLUDE	:=	$(foreach dir,$(INCLUDES),-I$(CURDIR)/$(dir)) \
			$(foreach dir,$(LIBDIRS),-I$(dir)/include) \
			-I$(CURDIR)/$(BUILD)

export LIBPATHS	:=	$(foreach dir,$(LIBDIRS),-L$(dir)/lib)

export APP_ICON := $(TOPDIR)/icon.jpg

ifeq ($(strip $(NO_ICON)),)
	export NROFLAGS += --icon=$(APP_ICON)
endif

ifeq ($(strip $(NO_NACP)),)
	export NROFLAGS += --nacp=$(CURDIR)/$(TARGET).nacp
endif

ifneq ($(APP_TITLEID),)
	export NACPFLAGS += --titleid=$(APP_TITLEID)
endif

.PHONY: $(BUILD) clean all

#---------------------------------------------------------------------------------
all: $(BUILD)

$(BUILD):
	@[ -d $@ ] || mkdir -p $@
	@$(MAKE) --no-print-directory -C $(BUILD) -f $(CURDIR)/Makefile

#---------------------------------------------------------------------------------
clean:
	@echo clean ...
	@rm -fr $(BUILD) $(TARGET).nro $(TARGET).nacp $(TARGET).elf

#---------------------------------------------------------------------------------
else
.PHONY:	all

DEPENDS	:=	$(OFILES:.o=.d)

#---------------------------------------------------------------------------------
all	:	$(OUTPUT).nro

ifeq ($(strip $(NO_NACP)),)
$(OUTPUT).nro	:	$(OUTPUT).elf $(OUTPUT).nacp
else
$(OUTPUT).nro	:	$(OUTPUT).elf
endif

$(OUTPUT).elf	:	$(OFILES)

$(OFILES_SRC)	: $(HFILES_BIN)

%.bin.o	%_bin.h :	%.bin
	@echo $(notdir $<)
	@$(bin2o)

-include $(DEPENDS)

#---------------------------------------------------------------------------------------
endif
#---------------------------------------------------------------------------------------
