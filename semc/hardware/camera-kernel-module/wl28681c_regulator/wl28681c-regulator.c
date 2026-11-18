// SPDX-License-Identifier: GPL-2.0
/**
 * wl28681c.c - Will Semiconductor WL28681C voltage regulator driver
 * Copyright (C) 2025 Sony Corporation
 *
 * Author: Sebastian Raase <sebastian.raase@sony.com>
 */

#include <linux/err.h>
#include <linux/i2c.h>
#include <linux/of.h>
#include <linux/of_gpio.h>
#include <linux/module.h>
#include <linux/regmap.h>
#include <linux/platform_device.h>
#include <linux/regulator/driver.h>
#include <linux/regulator/machine.h>
#include <linux/regulator/of_regulator.h>

#define WL28681C_LDO_COUNT 7

struct wl28681c {
	struct device *dev;
	struct regmap *regmap;
	struct regulator_desc rdesc[WL28681C_LDO_COUNT];
	struct regulator_dev *rdev[WL28681C_LDO_COUNT];
	int reset_gpio;
	struct regulator *reset_regulator;
	uint32_t off_time[WL28681C_LDO_COUNT];
};

static const struct regmap_range wl28681c_readable_ranges[] = {
	{ 0x00, 0x1E },
};

static const struct regmap_access_table wl28681c_readable_tab = {
	.yes_ranges = wl28681c_readable_ranges,
	.n_yes_ranges = ARRAY_SIZE(wl28681c_readable_ranges),
};

static const struct regmap_range wl28681c_writable_ranges[] = {
	{ 0x02, 0x14 },
	{ 0x1C, 0x1E },
};

static const struct regmap_access_table wl28681c_writable_tab = {
	.yes_ranges = wl28681c_writable_ranges,
	.n_yes_ranges = ARRAY_SIZE(wl28681c_writable_ranges),
};

static const struct regmap_range wl28681c_volatile_ranges[] = {
	{ 0x15, 0x1E },
};

static const struct regmap_access_table wl28681c_volatile_tab = {
	.yes_ranges = wl28681c_volatile_ranges,
	.n_yes_ranges = ARRAY_SIZE(wl28681c_volatile_ranges),
};

static const struct regmap_config wl28681c_regmap = {
	.reg_bits = 8,
	.val_bits = 8,
	.max_register = 0x1E,
	.rd_table = &wl28681c_readable_tab,
	.wr_table = &wl28681c_writable_tab,
	.volatile_table = &wl28681c_volatile_tab,
};

static int wl28681c_get_status(struct regulator_dev *rdev)
{
	struct wl28681c *chip = rdev_get_drvdata(rdev);
	int id = rdev_get_id(rdev);
	unsigned int status;
	int ret;

	ret = regulator_is_enabled_regmap(rdev);
	if (ret < 0) {
		dev_err(chip->dev, "failed to read enable register: %d", ret);
		return ret;
	}

	if (ret == 0)
		return REGULATOR_STATUS_OFF;

	ret = regmap_read(chip->regmap, 0x1B, &status);
	if (ret < 0) {
		dev_err(chip->dev, "failed to read status register: %d", ret);
		return ret;
	}

	if (status & (1 << id)) {
		return REGULATOR_STATUS_ERROR;
	} else {
		return REGULATOR_STATUS_ON;
	}
}

static int wl28681c_wait_ready(struct regulator_dev *rdev)
{
	const unsigned long TIMEOUT_MS = 100;

	struct wl28681c *chip = rdev_get_drvdata(rdev);
	int status, ret = 0;
	int id = rdev_get_id(rdev);
	unsigned long timeout = jiffies + jiffies_to_msecs(TIMEOUT_MS);

	do {
		status = wl28681c_get_status(rdev);
		switch (status) {
		case REGULATOR_STATUS_OFF:
		case REGULATOR_STATUS_ON:
		case REGULATOR_STATUS_BYPASS:
			ret = 0;
			break;

		case REGULATOR_STATUS_ERROR:
			ret = -ETIMEDOUT;
			usleep_range(1000, 1100);
			break;

		default:
			ret = status;
			dev_err(chip->dev, "Failed to get status of LDO%d ret:%d\n",
				id, ret);
			return ret;
		}
	} while (status == REGULATOR_STATUS_ERROR && timeout > jiffies);

	if (status == REGULATOR_STATUS_ERROR) {
		dev_err(chip->dev, "Timed out to turn on LDO%d\n", id);
	}

	return ret;
}

static int wl28681c_enable(struct regulator_dev *rdev)
{
	struct wl28681c *chip = rdev_get_drvdata(rdev);
	int ret, id = rdev_get_id(rdev);

	ret = regulator_enable_regmap(rdev);
	if (ret < 0) {
		dev_err(chip->dev, "Failed to enable LDO%d ret:%d\n",
			id, ret);
		return ret;
	}

	return wl28681c_wait_ready(rdev);
}

static int wl28681c_disable(struct regulator_dev *rdev)
{
	struct wl28681c *chip = rdev_get_drvdata(rdev);
	int ret, id = rdev_get_id(rdev);

	ret = regulator_disable_regmap(rdev);
	if (ret < 0) {
		dev_err(chip->dev, "Failed to disable LDO%d ret:%d\n",
			id, ret);
		return ret;
	}
	ret = wl28681c_wait_ready(rdev);
	if (rdev->use_count == 1 && rdev->supply && chip->off_time[id]) {
		dev_info(chip->dev, "disable LDO%d supply_name:%s off_time:%dus\n",
			id, rdev->supply_name, chip->off_time[id]);
		usleep_range(chip->off_time[id], chip->off_time[id]);
	}
	return ret;
}

static const struct regulator_ops wl28681c_ops = {
	.enable = wl28681c_enable,
	.disable = wl28681c_disable,
	.is_enabled = regulator_is_enabled_regmap,
	.list_voltage = regulator_list_voltage_linear,
	.map_voltage = regulator_map_voltage_linear,
	.get_voltage_sel = regulator_get_voltage_sel_regmap,
	.set_voltage_sel = regulator_set_voltage_sel_regmap,
	.get_status = wl28681c_get_status,
};

#define WL28681C_LDO(_name, _id, _supply, _min, _step, _steps, _linear_min_sel, _vout_reg) \
	[_id] = {                                              \
		.type = REGULATOR_VOLTAGE,                     \
		.owner = THIS_MODULE,                          \
		.name = _name,                                 \
		.supply_name = _supply,                        \
		.id = _id,                                     \
		.ops = &wl28681c_ops,                            \
		.of_match = of_match_ptr(_name),               \
		.regulators_node = of_match_ptr("regulators"), \
		.n_voltages = _steps,                          \
		.min_uV = _min,                                \
		.uV_step = _step,                              \
		.linear_min_sel = _linear_min_sel,                           \
		.vsel_reg  = _vout_reg,                        \
		.vsel_mask = 0xFF,                             \
		.enable_reg = 0x03,                            \
		.enable_mask = (1 << _id),                     \
	}

static const struct regulator_desc wl28681c_rdesc[WL28681C_LDO_COUNT] = {
	WL28681C_LDO("ldo1", 0, "vin12",  496000, 8000, 256, 61, 0x04),
	WL28681C_LDO("ldo2", 1, "vin12",  496000, 8000, 256, 61, 0x05),
	WL28681C_LDO("ldo3", 2, "vin34", 1372000, 8000, 256, 0,  0x06),
	WL28681C_LDO("ldo4", 3, "vin34", 1372000, 8000, 256, 0,  0x07),
	WL28681C_LDO("ldo5", 4, "vin5",  1372000, 8000, 256, 0,  0x08),
	WL28681C_LDO("ldo6", 5, "vin6",  1372000, 8000, 256, 0,  0x09),
	WL28681C_LDO("ldo7", 6, "vin7",  1372000, 8000, 256, 0,  0x0A),
};

static int wl28681c_i2c_probe(struct i2c_client *client)
{
	struct device *dev = &client->dev;
	struct wl28681c *chip;
	struct regulator_config config;
	int err, i;
	unsigned char deviceid[2];

	chip = devm_kzalloc(dev, sizeof(struct wl28681c), GFP_KERNEL);
	if (!chip)
		return -ENOMEM;

	i2c_set_clientdata(client, chip);
	chip->dev = dev;
	chip->regmap = devm_regmap_init_i2c(client, &wl28681c_regmap);
	if (IS_ERR(chip->regmap)) {
		err = PTR_ERR(chip->regmap);
		dev_err(dev, "failed to init regmap: %d", err);
		return err;
	}

	of_property_read_u32_array(dev->of_node, "off_time", chip->off_time, WL28681C_LDO_COUNT);

	chip->reset_gpio = of_get_named_gpio(dev->of_node, "reset-gpio", 0);
	if (gpio_is_valid(chip->reset_gpio)) {
		err = devm_gpio_request_one(dev, chip->reset_gpio,
			GPIOF_OUT_INIT_HIGH, "wl28681c_reset");
		if (err < 0) {
			dev_err(dev, "failed to request reset gpio %d: %d",
				chip->reset_gpio, err);
			return err;
		}
	} else {
		chip->reset_regulator = regulator_get(dev, "cs");
		if (chip->reset_regulator) {
			int ret = regulator_enable(chip->reset_regulator);
			if (ret) {
				dev_err(dev, "reset_regulator enable failed %d\n", ret);
				return ret;
			}
		}
	}

	err = regmap_bulk_read(chip->regmap, 0x00, deviceid, 2);
	if (err < 0) {
		dev_err(dev, "failed to read id: %d", err);
		return err;
	}
	if (deviceid[0] != 0x0D) {
		dev_err(dev, "unknown device id 0x%02x 0x%02x",
			deviceid[0], deviceid[1]);
		return -EINVAL;
	}
	dev_info(dev, "wl28681c revision 0x%02x", deviceid[1]);

	for (i = 0; i < WL28681C_LDO_COUNT; i++) {
		memset(&config, 0, sizeof(config));
		config.dev = chip->dev;
		config.driver_data = chip;
		config.regmap = chip->regmap;

		chip->rdev[i] = devm_regulator_register(chip->dev,
			&wl28681c_rdesc[i], &config);
		if (IS_ERR(chip->rdev[i])) {
			err = PTR_ERR(chip->rdev[i]);
			dev_err(chip->dev,
			        "failed to register regulator %s: %d",
			        wl28681c_rdesc[i].name, err);
			return err;
		}
	}

	if (chip->reset_regulator) {
		(void)regulator_disable(chip->reset_regulator);
		regulator_put(chip->reset_regulator);
		chip->reset_regulator = NULL;
	}

	return 0;
}

static void wl28681c_i2c_remove(struct i2c_client *client)
{
	struct wl28681c *chip = i2c_get_clientdata(client);
	if (gpio_is_valid(chip->reset_gpio)) {
		gpio_direction_output(chip->reset_gpio, 0);
	}
}

static const struct i2c_device_id wl28681c_i2c_id[] = {
	{ "wl28681c", 0 },
	{ },
};
MODULE_DEVICE_TABLE(i2c, wl28681c_i2c_id);

static struct i2c_driver wl28681c_regulator_driver = {
	.driver = {
		.name = "wl28681c-regulator",
	},
	.probe = wl28681c_i2c_probe,
	.remove = wl28681c_i2c_remove,
	.id_table = wl28681c_i2c_id,
};
module_i2c_driver(wl28681c_regulator_driver);

MODULE_SOFTDEP("pre: i2c-msm-geni");
MODULE_DESCRIPTION("wl28681c voltage regulator driver");
MODULE_LICENSE("GPL");