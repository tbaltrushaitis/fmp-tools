##  ------------------------------------------------------------------------  ##
##                                Build Project                               ##
##  ------------------------------------------------------------------------  ##
##  Since we rely on paths relative to the makefile location,
##  abort if make isn't being run from there.
$(if $(findstring /,$(MAKEFILE_LIST)),$(error Please only invoke this makefile from the directory it resides in))
THIS_FILE := $(lastword $(MAKEFILE_LIST))
TO_NULL = 2>&1 >/dev/null

$(shell set -x)

##  ------------------------------------------------------------------------  ##
##  Suppress display of executed commands
##  ------------------------------------------------------------------------  ##
$(VERBOSE).SILENT:

##  ------------------------------------------------------------------------  ##
.EXPORT_ALL_VARIABLES:
# .IGNORE:

##  ------------------------------------------------------------------------  ##
##  Use one shell to run all commands in a given target rather than using
##  the default setting of running each command in a separate shell
##  ------------------------------------------------------------------------  ##
# .ONESHELL:

##  ------------------------------------------------------------------------  ##
##  Emits a warning if you are referring to Make variables that don’t exist.
##  ------------------------------------------------------------------------  ##
# MAKEFLAGS += --warn-undefined-variables

##  ------------------------------------------------------------------------  ##
##  Removes a large number of built-in rules. Remove "magic" and only do
##  what we tell Make to do.
##  ------------------------------------------------------------------------  ##
MAKEFLAGS += --no-builtin-rules

##  ========================================================================  ##
$(shell [ -f ./.env ] || echo "NODE_ENV=production" >> .env)


##  ========================================================================  ##
##  Environment variables for the build
##  ========================================================================  ##
include .env

# The shell in which to execute make rules
SHELL := /bin/bash

# Escaping for special characters
EQUALS = =


##  ========================================================================  ##
DT = $(shell date +'%T')
TS = $(shell date +'%s')
DZ = $(shell date +'%Y%m%dT%H%M%S%:z')
##  ------------------------------------------------------------------------  ##

WD := $(shell pwd -P)
DIR_HOME := $(shell cd ~ && pwd -P)
BD := $(WD)/bin

BIN := ./bin
SRC := ./src
DST := $(DIR_HOME)/.$(APP_PREF)
BST := $(DIR_HOME)/bin


##  ------------------------------------------------------------------------  ##
##  Colors
##  ------------------------------------------------------------------------  ##
include $(BIN)/Colors


##  ------------------------------------------------------------------------  ##
##  Shorthands
##  ------------------------------------------------------------------------  ##
LN := ln -sf
CP := cp -pr --backup=simple # --backup=numbered

ARGS = $(shell echo "$@" | tr [:upper:] [:lower:])
STG  = $(shell echo "$@" | tr [:lower:] [:upper:])

DAT = [$(Gray)$(DT)$(NC)]
BEGIN = $(Yellow)$(On_Blue)BEGIN$(NC) RECIPE
RESULT = $(White)$(On_Purple)RESULT$(NC)
DONE = $(White)$(On_Green)DONE$(NC) RECIPE
FINE = $(Yellow)$(On_Green)FINISHED$(NC)
TARG = [ $(Orange)$@$(NC) ]
THIS = [ $(Red)$(THIS_FILE)$(NC) ]
OKAY = [ $(Green)OK$(NC) ]
GOOD = [ $(Green)GOOD$(NC) ]


##  ------------------------------------------------------------------------  ##
##                               ENVIRONMENT                                  ##
##  ------------------------------------------------------------------------  ##
NODE_ENV := $(shell grep NODE_ENV ./.env | cut -d "=" -f 2)
APP_ENV := $(NODE_ENV)
DEBUG := $(shell grep DEBUG ./.env | cut -d "=" -f 2)
OS := $(shell env | grep OS= | cut -d "=" -f 2)
APP_DEBUG := $(DEBUG)
ifeq ($(APP_ENV),)
$(info $(DAT) $(Orange)APP_ENV$(NC) $(Yellow)$(On_Red)NOT DETECTED$(NC)!)
endif

$(info $(DAT) $(Cyan)OS$(NC): [$(BGreen)$(OS)$(NC)]);
$(info $(DAT) $(Cyan)BD$(NC): [$(BGreen)$(BD)$(NC)]);
$(info $(DAT) $(Cyan)BIN$(NC): [$(BGreen)$(BIN)$(NC)]);
$(info $(DAT) $(Cyan)SRC$(NC): [$(BGreen)$(SRC)$(NC)]);
$(info $(DAT) $(Cyan)HOME$(NC): [$(BGreen)$(DIR_HOME)$(NC)]);
$(info $(DAT) $(Cyan)DST$(NC): [$(BGreen)$(DST)$(NC)]);
$(info $(DAT) $(Cyan)BST$(NC): [$(BGreen)$(BST)$(NC)]);


##  ------------------------------------------------------------------------  ##
##                                 SCRIPTS                                    ##
##  ------------------------------------------------------------------------  ##
SCRIPT_FILES = $(wildcard $(SRC)/_*.sh)
SCRIPT_NAMES = $(basename $(notdir $(SCRIPT_FILES)))
SCRIPT_ALIASES = $(subst _,$(APP_PREF),$(SCRIPT_NAMES))
BINS = $(addprefix $(DST)/,$(addsuffix .sh,$(SCRIPT_NAMES)))
WCNT = $(words $(SCRIPT_FILES))

$(info $(DAT) $(Cyan)COMMANDS$(NC) ($(BRed)$(WCNT)$(NC)): [$(White)$(SCRIPT_ALIASES)$(NC)]);
# $(info $(DAT) $(Cyan)COMMANDS COUNT$(NC): [$(Red)$(WCNT)$(NC)]);
# $(info $(DAT) $(Cyan)SCRIPT FILES$(NC): [$(Gray)$(SCRIPT_FILES)$(NC)]);
# $(info $(DAT) $(Cyan)SCRIPT NAMES$(NC): [$(Gray)$(SCRIPT_NAMES)$(NC)]);
# $(info $(DAT) $(Cyan)BINS$(NC): [$(Gray)$(BINS)$(NC)]);


##  ------------------------------------------------------------------------  ##
PHONY := _default

_default: all ;

##  ------------------------------------------------------------------------  ##
.PHONY += line

# line: ;
# 	@ echo -e ${Gray}${DL}${NC} ;


##  ------------------------------------------------------------------------  ##
##  Query the default goal
##  ------------------------------------------------------------------------  ##
ifeq ($(.DEFAULT_GOAL),)
.DEFAULT_GOAL := _default
endif
# $(shell make goals);
# $(MAKEFILE) goals
$(info $(DAT) $(Yellow)$(On_Purple)GOALS$(NC));
$(info $(DAT)   \-- $(Orange)DEFAULT$(NC): [$(Purple)$(.DEFAULT_GOAL)$(NC)]);
$(info $(DAT)   \-- $(Orange)CURRENT$(NC): [$(Purple)$(MAKECMDGOALS)$(NC)]);
$(info ${Blue}===========================================================${NC});


##  ------------------------------------------------------------------------  ##
##                             CREATE PROJECT PATHs                           ##
##  ------------------------------------------------------------------------  ##
PHONY += mkdirs

mkdirs: ;
	@ [ -d $(DST) ] || mkdir -p "$(DST)" && chmod 775 "$(DST)"
	@ echo -e $(DAT) $(DONE) $(TARG)


##  ------------------------------------------------------------------------  ##
PHONY += build

build: $(BINS) ;
	@ echo -e $(DAT) $(DONE): $(TARG)
	@ echo -e ${Gray}${DL}${NC}

$(DST)/_%.sh: $(SRC)/_%.sh ;
	@ $(CP) "$(SRC)/_$*.sh" $@
	@ echo -e $(DAT) $(TARG) "\t" $(OKAY)

$(DST)/_.sh: $(SRC)/_.sh ;
	@ $(CP) $(SRC)/_.sh $@
	@ echo -e $(DAT) $(TARG) "\t" $(OKAY)


##  ------------------------------------------------------------------------  ##
##                                  INCLUDES                                  ##
##  ------------------------------------------------------------------------  ##
include bin/*.mk


##  ------------------------------------------------------------------------  ##
PHONY += clean

clean: ;
	@ $(RM) $(addprefix "$(BST)/",$(SCRIPT_ALIASES))
	@ $(RM) -r $(BST)/banner
	@ $(RM) -rf $(DST)
	@ echo -e $(DAT) $(DONE) $(TARG)

done: ;
	@ echo -e $(DAT) $(DONE) $(TARG)


##  ------------------------------------------------------------------------  ##
PHONY += setup setup-assets setup-banners

setup:| mkdirs setup-assets setup-banners ;
	@ echo -e $(DAT) $(DONE) $(TARG)
	@ echo -e ${Gray}${DL}${NC}
	# @ make line

setup-assets: ;
	@ $(CP) ${BD}/.bash_colors ${DST}/
	@ $(CP) ${SRC}/.env ${DST}/
	@ $(CP) ${SRC}/.fmprc ${DST}/
	@ echo -e $(DAT) $(DONE) $(TARG)

setup-banners: ;
	@ $(CP) ${SRC}/banner ${DST}/
	@ echo -e $(DAT) $(DONE) $(TARG)


##  ------------------------------------------------------------------------  ##
PHONY += deploy deploy-assets deploy-links

deploy:| deploy-assets deploy-links ;
	@ echo -e $(DAT) $(DONE) $(TARG)
	@ echo -e ${Gray}${DL}${NC}

deploy-assets: ;
	@ $(LN) ${DST}/banner ${BST}/banner
	@ echo -e $(DAT) $(DONE) $(TARG)
	# @ make line
	@ echo -e ${Gray}${DL}${NC}

deploy-links: ;
	@ for IC in `seq 1 ${WCNT}`; do 												\
	ISCRIPT=`echo ${BINS} | cut -d" " -f $${IC}`; 					\
	IALIAS=`echo ${SCRIPT_ALIASES} | cut -d" " -f $${IC}`;	\
	M_COM="$(LN) $${ISCRIPT} $(BST)/$${IALIAS}"; 						\
	echo -e $(DAT) [$(Orange)$${IC}$(NC)]"\t"[${Cyan}$${IALIAS}${NC}]"\t" $(GOOD) ; \
	$${M_COM}; \
	done;
	@ echo -e $(DAT) $(DONE) $(TARG)
	# @ $(MAKE) line;
	@ echo -e ${Gray}${DL}${NC}


##  ------------------------------------------------------------------------  ##
PHONY += cycle

cycle:| setup build deploy ;


##  ------------------------------------------------------------------------  ##
PHONY += all dev

all:| clean cycle banner help ;
dev:| clean rights cycle banner help ;


##  ------------------------------------------------------------------------  ##
##  Declare the contents of the .PHONY variable as phony. We keep that
##  information in a variable so we can use it in if_changed and friends.
##  ------------------------------------------------------------------------  ##
.PHONY: $(PHONY)

##  ------------------------------------------------------------------------  ##
