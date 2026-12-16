#!/usr/bin/env bash

###################### COPYRIGHT/COPYLEFT ######################

# (C) 2020..2022 Michael Soegtrop

# Released to the public under the
# Creative Commons CC0 1.0 Universal License
# See https://creativecommons.org/publicdomain/zero/1.0/legalcode.txt

###################### CONTROL VARIABLES #####################

# The two lines below are used by the package selection script
COQ_PLATFORM_VERSION_TITLE="Rocq 9.2.1 (released December 2026) with the first package pick from August 2026"
COQ_PLATFORM_VERSION_SORTORDER="1"

COQ_PLATFORM_PACKAGE_PICK_POSTFIX="~9.2~2026.08"

# The corresponding Rocq development branch and tag
COQ_PLATFORM_COQ_BRANCH="v9.2"
COQ_PLATFORM_COQ_TAG="9.2.1"

COQ_PLATFORM_USE_DEV_REPOSITORY="N"

COQ_PLATFORM_VERSION_DESCRIPTION="This version of Rocq Platform 2026.08 includes Rocq 9.2.1, released in December 2026. "
COQ_PLATFORM_VERSION_DESCRIPTION+='This is the **latest release version** of the Rocq Platform and recommended for general application. '

COQ_PLATFORM_OCAML_VERSION="4.14.2"

###################### PACKAGE SELECTION #####################

PACKAGES=""

# - Comment out packages you do not want.
# - Packages which take a long time to build should be given last.
#   There is some evidence that they are built early then.
# - Versions ending with ~flex are identical to the opam package without the
#   ~flex extension, except that version restrictions have been relaxed.

########## BASE PACKAGES ##########

# Coq needs a patched ocamlfind to be relocatable by installers
PACKAGES="${PACKAGES} PIN.ocamlfind.1.9.8+relocatable"

# Since dune does support Rocq, it is explicitly selected
# 3.17.2 has issues on Windows: cairo doesn't find cairo.h
PACKAGES="${PACKAGES} PIN.dune.3.23.1"
PACKAGES="${PACKAGES} PIN.dune-configurator.3.23.1"

# Rocq 9.2.1 (bug-fix release: soundness fixes, .vo magic number changed).
# coq.9.2.x is the compatibility meta-package added for Rocq 9.2.
# It allows packages still depending on "coq" to resolve against Rocq 9.2.
# The Stdlib is released separately: rocq-stdlib 9.2.0 also works with 9.2.1.
PACKAGES="${PACKAGES} PIN.coq.9.2.1"
PACKAGES="${PACKAGES} PIN.rocq-stdlib.9.2.0"

########## IDE PACKAGES ##########

if [[ "${COQ_PLATFORM_EXTENT}" =~ ^[iIfFxX] ]]
then
  PACKAGES="${PACKAGES} rocqide.9.2.1"
  PACKAGES="${PACKAGES} vsrocq-language-server.2.4.3+1"
fi

########## "FULL" ROcq PLATFORM PACKAGES ##########

if [[ "${COQ_PLATFORM_EXTENT}" =~ ^[fFxX] ]]
then
  # Some dependencies which need to be installed upfront to avoid recompilation.
  PACKAGES="${PACKAGES} sexplib.v0.16.0"

  # Standard library extensions
  PACKAGES="${PACKAGES} rocq-bignums.9.0.0+rocq9.2" # updated for Rocq 9.2
  PACKAGES="${PACKAGES} coq-ext-lib.0.13.2"          # updated
  PACKAGES="${PACKAGES} rocq-stdpp.1.13.0"          # local

  # General mathematics
  PACKAGES="${PACKAGES} elpi.4.1.1 rocq-elpi.3.7.0" # updated for Rocq 9.2
  PACKAGES="${PACKAGES} rocq-hierarchy-builder.1.10.4" # updated

  # MathComp 2.6.0 is the known-good version used with Rocq 9.2.
  PACKAGES="${PACKAGES} rocq-mathcomp-ssreflect.2.6.0"
  PACKAGES="${PACKAGES} rocq-mathcomp-fingroup.2.6.0"
  PACKAGES="${PACKAGES} rocq-mathcomp-algebra.2.6.0"
  PACKAGES="${PACKAGES} rocq-mathcomp-solvable.2.6.0"
  PACKAGES="${PACKAGES} rocq-mathcomp-field.2.6.0"
  PACKAGES="${PACKAGES} rocq-mathcomp-character.2.6.0"
  PACKAGES="${PACKAGES} rocq-mathcomp-bigenough.1.0.4"
  PACKAGES="${PACKAGES} rocq-mathcomp-finmap.2.2.4"
  PACKAGES="${PACKAGES} rocq-mathcomp-real-closed.2.0.6"
  PACKAGES="${PACKAGES} rocq-mathcomp-multinomials.2.5.0"

  # Incompatible with MathComp 2.6.0.
  PACKAGES="${PACKAGES} rocq-mathcomp-zify.1.7.0+2.4+9.0" # updated
  PACKAGES="${PACKAGES} coq-coquelicot.3.4.5"           # updated

  # Number theory

  # rocq-coqprime 1.9.1 changes the statement of Zp.rel_prime_is_inv, which breaks
  # coq-fiat-crypto 0.1.6 (src/Util/NumTheoryUtil.v). Fixed in fiat-crypto master
  # by mit-plv/fiat-crypto#2473, not released yet.
  PACKAGES="${PACKAGES} rocq-coqprime.1.9.0" # waiting for a fiat-crypto release including mit-plv/fiat-crypto#2473 before moving to 1.9.1
  PACKAGES="${PACKAGES} rocq-coqprime-generator.1.1.3"

  # Numerical mathematics
  PACKAGES="${PACKAGES} coq-flocq.4.2.2"

  PACKAGES="${PACKAGES} coq-interval.4.11.5" # update to 4.11.5 

  PACKAGES="${PACKAGES} coq-gappa.1.11.0"

  # Standalone Gappa is not affected by the Rocq version constraint.
  PACKAGES="${PACKAGES} gappa.1.6.0"

  # Constructive mathematics
  PACKAGES="${PACKAGES} coq-math-classes.9.2.0" # updated for Rocq 9.2

  PACKAGES="${PACKAGES} coq-corn.9.2.0" # Rocq 9.2 release (9.0.0 does not compile with Rocq 9.2)

  # Homotopy Type Theory (HoTT)
  # coq-hott 9.2 uses a local opam patch to build on Windows (HoTT/Coq-HoTT#2485).
  PACKAGES="${PACKAGES} coq-hott.9.2" # Rocq 9.2 release, see rocq-prover/opam#3959

  # Univalent Mathematics (UniMath)
  if [ "${BITSIZE}" == "64" ]
  then
    case "$COQ_PLATFORM_UNIMATH" in
      [yY]) PACKAGES="${PACKAGES} coq-unimath.20260603" ;;
      [nN]) true ;;
      *) echo "Illegal value for COQ_PLATFORM_UNIMATH - aborting"; false ;;
    esac
  fi

  # Code extraction

  # rocq-simple-io 1.12.0 supports Rocq 9.2 but requires dune >= 3.23 (hence
  # the dune 3.23.1 pin above).
  # coq-quickchick 2.2.0 still depends on "coq-simple-io", and there is no
  # coq-simple-io 1.12.0 compatibility package, so coq-simple-io 1.11.0 (with
  # the local patch for the Rocq 9.2 API in
  # opam-coq-archive/released/packages/coq-simple-io) is still installed too.
  # Both packages install into user-contrib/SimpleIO. Drop coq-simple-io 1.11.0
  # and the local patch once upstream publishes coq-simple-io 1.12.0.
  PACKAGES="${PACKAGES} rocq-simple-io.1.12.0"

  # Proof automation / generation / helpers

  # coq-menhirlib 20260209 requires coq >= 8.13 & < 9.3.
  # This is now compatible thanks to the new coq.9.2.0 meta-package.
  PACKAGES="${PACKAGES} coq-menhirlib.20260209 menhir.20260209"

  PACKAGES="${PACKAGES} rocq-equations.1.3.2+9.2" # Rocq 9.2 release
  PACKAGES="${PACKAGES} rocq-aac-tactics.9.0.0"

  # No Rocq 9.2 release published. Local opam modifications:
  # - coq-unicoq 1.6+9.1: Coq upper bound relaxed (< 9.2.0~ -> < 9.3~), the
  #   sources compile unchanged with Rocq 9.2.
  # - coq-mtac2 1.4+9.1: source patch for the Rocq 9.2 OCaml API (applied only
  #   for coq >= 9.2). See opam-coq-archive/released/packages/coq-mtac2.
  PACKAGES="${PACKAGES} coq-unicoq.1.6+9.1"
  PACKAGES="${PACKAGES} coq-mtac2.1.4+9.1" # linked with unicoq

  # QuickChick 2.2.0 only requires coq >= 8.15~ and depends on
  # coq-simple-io >= 1.6.0 (1.11.0, patched locally, see above).
  PACKAGES="${PACKAGES} coq-quickchick.2.2.0"

  PACKAGES="${PACKAGES} coq-hammer-tactics.1.3.3+9.2" # updated for Rocq 9.2

  if [[ "$OSTYPE" != cygwin ]]
  then
    # coq-hammer does not work on Windows because it heavily relies on fork.
    PACKAGES="${PACKAGES} coq-hammer.1.3.3+9.2"
    PACKAGES="${PACKAGES} eprover.3.1"
    PACKAGES="${PACKAGES} z3_tptp.4.13.0"
  fi

  PACKAGES="${PACKAGES} coq-coqeal.2.1.2"
  PACKAGES="${PACKAGES} rocq-libhyps.4.0"

  # Local opam modification required: coq-itauto 9.1.0 has a Coq upper bound
  # (< 9.2~, relaxed to < 9.3~) and a source patch for the Rocq 9.2 OCaml API
  # (applied only for coq >= 9.2). See opam-coq-archive/released/packages/coq-itauto.
  PACKAGES="${PACKAGES} coq-itauto.9.1.0"

  # General mathematics
  PACKAGES="${PACKAGES} coq-mathcomp-analysis.1.20.0"

  # coq-mathcomp-algebra-tactics is no longer needed: its tactics (ring, field,
  # lra, nra, psatz) are part of MathComp 2.6.0 (rocq-mathcomp-algebra), and the
  # standalone project is deprecated upstream.

  PACKAGES="${PACKAGES} rocq-relation-algebra.1.9.1"

  # Formal languages, compilers and code verification

  # Local opam modification required: coq-reglang 1.2.2 requires coq < 9.2~ and
  # MathComp ssreflect < 2.6~ (relaxed to < 9.3~ and < 2.7~), plus the unreleased
  # upstream fix coq-community/reglang#79 (applied only for MathComp >= 2.6).
  # See opam-coq-archive/released/packages/coq-reglang.
  PACKAGES="${PACKAGES} coq-reglang.1.2.2"

  PACKAGES="${PACKAGES} rocq-iris.4.5.0"
  PACKAGES="${PACKAGES} rocq-iris-heap-lang.4.5.0"

  # Local opam modification required: coq-ott 0.34 has a Coq upper bound
  # (< 9.2~) which excludes coq.9.2.0 (relaxed to < 9.3~).
  PACKAGES="${PACKAGES} coq-ott.0.34"
  PACKAGES="${PACKAGES} ott.0.34"

  PACKAGES="${PACKAGES} coq-mathcomp-word.3.5"   # Update for Rocq 9.2

  # CompCert 3.18 requires coq < 9.3~ (3.17 required coq < 9.2~).
  case "$COQ_PLATFORM_COMPCERT" in
    [yY]) PACKAGES="${PACKAGES} coq-compcert.3.18" ;;
    [nN]) true ;;
    *) echo "Illegal value for COQ_PLATFORM_COMPCERT - aborting"; false ;;
  esac

  # VST 2.17 requires CompCert 3.18 and coq-vst-zlist 2.13 (coq < 9.4~).
  case "$COQ_PLATFORM_VST" in
    [yY]) PACKAGES="${PACKAGES} coq-vst.2.17" ;;
    [nN]) true ;;
    *) echo "Illegal value for COQ_PLATFORM_VST - aborting"; false ;;
  esac

  # DpdGraph 1.0+9.1 accepts Rocq 9.2 since rocq-prover/opam#3951.
  PACKAGES="${PACKAGES} coq-dpdgraph.1.0+9.1"
fi

########## EXTENDED ROcq PLATFORM PACKAGES ##########

if [[ "${COQ_PLATFORM_EXTENT}" =~ ^[xX] ]]
then

  # Proof automation / generation / helpers

  PACKAGES="${PACKAGES} coq-deriving.0.2.3"

  if [ "${BITSIZE}" == "64" ]
  then
    PACKAGES="${PACKAGES} rocq-metarocq.1.5.1+9.2"
  fi

  # General mathematics

  # coq-extructures 0.6.0 supports coq 9.0 - 9.2 and MathComp ssreflect 2.5 - 2.6
  # (0.5.0 required coq < 9.1~ and MathComp ssreflect < 2.6~).
  PACKAGES="${PACKAGES} coq-extructures.0.6.0"

  # Gallina extensions
  # Local opam modification required: the plugin needs a patch for the Rocq 9.2
  # API (Typeops.type_of_constant_in now takes a UVars.Instance.t).
  PACKAGES="${PACKAGES} coq-reduction-effects.0.1.6"
  PACKAGES="${PACKAGES} coq-record-update.0.3.6"

  # Fiat Crypto, Bedrock2, Rupicola and dependencies
  if [ "${BITSIZE}" == "64" ]
  then
    case "$COQ_PLATFORM_FIATCRYPTO" in
      [yY])
        # These packages use old "coq >= ..." dependencies without a 9.2
        # upper bound. The new coq.9.2.0 compatibility meta-package should
        # therefore allow OPAM to resolve them against Rocq 9.2.
        PACKAGES="${PACKAGES} coq-coqutil.0.0.7"
        # Local opam modification required: LiftLetsMap.v (perf test) is removed
        # from the build, it overflows the stack with the default ulimit.
        PACKAGES="${PACKAGES} coq-rewriter.0.0.21"
        PACKAGES="${PACKAGES} coq-riscv.0.0.6"
        PACKAGES="${PACKAGES} coq-bedrock2.0.0.9"
        PACKAGES="${PACKAGES} coq-bedrock2-compiler.0.0.9"
        PACKAGES="${PACKAGES} coq-rupicola.0.0.11"
        PACKAGES="${PACKAGES} coq-fiat-crypto.0.1.6"
        ;;
      [nN]) true ;;
      *) echo "Illegal value for COQ_PLATFORM_FIATCRYPTO - aborting"; false ;;
    esac
  fi
fi