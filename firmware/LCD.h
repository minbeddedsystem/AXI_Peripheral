#ifndef SRC_DRIVER_LCD_LCD_H_
#define SRC_DRIVER_LCD_LCD_H_

#include <stdint.h>
#include "../../HAL/I2C/I2C.h"
#include "../../common/delay/delay.h"

#define LCD_I2C_ADDR    0x27

#define LCD_RS          0x01    // P0: Register Select
#define LCD_RW          0x02    // P1: Read/Write
#define LCD_EN          0x04    // P2: Enable
#define LCD_BL          0x08    // P3: Backlight

#define LCD_CMD_CLEAR       0x01
#define LCD_CMD_HOME        0x02
#define LCD_CMD_ENTRY       0x06
#define LCD_CMD_DISPLAY_ON  0x0C
#define LCD_CMD_FUNC_SET    0x28
#define LCD_CMD_LINE1       0x80
#define LCD_CMD_LINE2       0xC0

void LCD_Init(I2C_TypeDef_t *i2c);
void LCD_Clear(I2C_TypeDef_t *i2c);
void LCD_SetCursor(I2C_TypeDef_t *i2c, uint8_t row, uint8_t col);
void LCD_WriteChar(I2C_TypeDef_t *i2c, char c);
void LCD_WriteString(I2C_TypeDef_t *i2c, char *str);
void LCD_WriteInt(I2C_TypeDef_t *i2c, uint32_t num);

#endif
