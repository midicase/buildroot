################################################################################
#
# svtjpegxs
#
################################################################################

# v0.10.0, matching the rumo repo's SVT-JPEG-XS submodule pin. FFmpeg compiles in this
# version's CPU_FLAGS_ALL, so rebuild ffmpeg (ffmpeg-dirclean) whenever this moves.
SVTJPEGXS_VERSION = 01bc7cc7123d2e4a3e330632fabec873f3cee62b
SVTJPEGXS_SITE = $(call github,OpenVisualCloud,SVT-JPEG-XS,$(SVTJPEGXS_VERSION))

SVTJPEGXS_INSTALL_STAGING = YES
SVTJPEGXS_LICENSE = BSD+Patent
SVTJPEGXS_LICENSE_FILES = LICENSE.md

SVTJPEGXS_DEPENDENCIES = host-cmake

SVTJPEGXS_CONF_OPTS += \
          -DCMAKE_BUILD_TYPE=Release \
          -DCMAKE_INSTALL_PREFIX=/usr

$(eval $(cmake-package))
