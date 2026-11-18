/* SPDX-License-Identifier: GPL-2.0-only */
#ifndef CNSS_WONDER_BRIDGE_H
#define CNSS_WONDER_BRIDGE_H
#include "wondertap.h"
/* Registration descriptor only: the auxiliary device owns its own copy. */
struct cnss_wonder_priv {
    enum wondertap_ver ver;
    const struct wondertap_ops *wonder_ops;
};
#endif
