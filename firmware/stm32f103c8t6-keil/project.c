#include "stm32f10x.h"
#include <stdio.h>

#define LCD_ADDR 0x4E   


volatile uint16_t result_1 = 0;
volatile uint16_t result_2 = 0;
volatile uint8_t new_data_1 = 0;
volatile uint8_t new_data_2 = 0;
volatile uint8_t PIR_1 = 0;
volatile uint8_t PIR_2 = 0;

void feedback_system(uint8_t PIR_data, uint16_t ultrasonik_data, int a){
	if (a == 0){
		if (PIR_data == 1){
			GPIOA -> BSRR = (1 << 0);
		}
		else {
			GPIOA -> BRR = (1 << 0);
		}
	}
	else if (a == 1){
		if (PIR_data == 1){
			GPIOA -> BSRR = (1 << 1);
		}
		else {
			GPIOA -> BRR = (1 << 1);
		}
	}
		
	if (a == 0){
		if (ultrasonik_data <= 100 && ultrasonik_data > 30){
			GPIOA ->BSRR = (1 << 2);
			GPIOA -> BRR = (1 << 3);
			GPIOA -> BRR = (1 << 6);
		}
		else if (ultrasonik_data <= 30){
			GPIOA -> BSRR = (1 << 3);
			GPIOA -> BSRR = (1 << 6);
			GPIOA -> BRR = (1 << 2);
		}
		else {
            GPIOA->BRR  = (1 << 2) | (1 << 3) | (1 << 6); 
        }
	}
	else if (a == 1){
		if (ultrasonik_data <= 100 && ultrasonik_data > 30){
			GPIOA ->BSRR = (1 << 4);
			GPIOA -> BRR = (1 << 5);
			GPIOA -> BRR = (1 << 7);
		}
		else if (ultrasonik_data <= 30){
			GPIOA -> BSRR = (1 << 5);
			GPIOA -> BSRR = (1 << 7);
			GPIOA -> BRR = (1 << 4);
		}
		else {
            GPIOA->BRR  = (1 << 4) | (1 << 5) | (1 << 7); // Hepsini Söndür
        }
	}
}
		
char lcd_buffer[32];

void simple_delay(int delay)
{
    for (volatile int i = 0; i < delay * 10000; i++);
}

void I2C_Write(uint8_t data)
{
    uint32_t timeout;

    timeout = 100000;
    while ((I2C1->SR2 & I2C_SR2_BUSY) && --timeout);

    if (timeout == 0)
        return;

    I2C1->CR1 |= I2C_CR1_START;

    timeout = 100000;
    while (!(I2C1->SR1 & I2C_SR1_SB) && --timeout);

    if (timeout == 0)
        return;

    I2C1->DR = LCD_ADDR;

    timeout = 100000;
    while (!(I2C1->SR1 & I2C_SR1_ADDR) && --timeout);

    if (timeout == 0)
    {
        I2C1->CR1 |= I2C_CR1_STOP;
        return;
    }

    (void)I2C1->SR1;
    (void)I2C1->SR2;

    timeout = 100000;
    while (!(I2C1->SR1 & I2C_SR1_TXE) && --timeout);

    if (timeout == 0)
    {
        I2C1->CR1 |= I2C_CR1_STOP;
        return;
    }

    I2C1->DR = data;

    timeout = 100000;
    while (!(I2C1->SR1 & I2C_SR1_BTF) && --timeout);

    if (timeout == 0)
    {
        I2C1->CR1 |= I2C_CR1_STOP;
        return;
    }

    I2C1->CR1 |= I2C_CR1_STOP;
}

void LCD_SendNibble(uint8_t nibble)
{
    uint8_t data = (nibble & 0xF0) | 0x08; // Backlight ON

    I2C_Write(data | 0x04); // EN = 1
    simple_delay(1);

    I2C_Write(data);        // EN = 0
    simple_delay(1);
}

void LCD_Send(uint8_t data, uint8_t rs)
{
    uint8_t high_nibble = data & 0xF0;
    uint8_t low_nibble  = (data << 4) & 0xF0;
    uint8_t ctrl = 0x08 | rs; // Backlight ON, RW=0

    I2C_Write(high_nibble | ctrl | 0x04);
    I2C_Write(high_nibble | ctrl);

    I2C_Write(low_nibble | ctrl | 0x04);
    I2C_Write(low_nibble | ctrl);
}

void LCD_Init(void)
{
    RCC->APB2ENR |= (1 << 0);  
    RCC->APB2ENR |= (1 << 3);   
    RCC->APB1ENR |= (1 << 21);  
    GPIOB->CRL &= ~(0xFF000000);
    GPIOB->CRL |=  (0xFF000000);
    RCC->APB1RSTR |=  (1 << 21);
    simple_delay(1);
    RCC->APB1RSTR &= ~(1 << 21);
    I2C1->CR1 = 0;
    I2C1->CR2 = 36;       
    I2C1->CCR = 180;      
    I2C1->TRISE = 37;
    I2C1->CR1 |= I2C_CR1_PE;
    simple_delay(50);
    LCD_SendNibble(0x30);
    simple_delay(5);
    LCD_SendNibble(0x30);
    simple_delay(1);
    LCD_SendNibble(0x30);
    simple_delay(1);
    LCD_SendNibble(0x20);
    simple_delay(1);
    LCD_Send(0x28, 0); 
    LCD_Send(0x08, 0); 
    LCD_Send(0x01, 0); 
    simple_delay(2);
    LCD_Send(0x06, 0); 
    LCD_Send(0x0C, 0);
}

void LCD_Print(char *str)
{
    while (*str)
    {
        LCD_Send((uint8_t)(*str++), 1);
    }
}
int main(void)
{
		RCC->APB2ENR |= (1 << 14); 
    RCC->APB2ENR |= (1 << 2);  
    GPIOA->CRH &= ~(0x00000F00);
    GPIOA->CRH |=  (0x00000400);
		GPIOA->CRL = 0x22222222;
		GPIOA->BRR = 0x00FF;
    USART1->CR1 = 0x2024;  
    USART1->BRR = 625;    
    NVIC_EnableIRQ(USART1_IRQn);
    LCD_Init();
    LCD_Send(0x80, 0);
    LCD_Print("Sistem Hazir...");
    while (1)
    {
        if (new_data_1 || new_data_2)
        {
            new_data_1 = 0;
						new_data_2 = 0;
            
            LCD_Send(0x80, 0);
						snprintf(lcd_buffer, sizeof(lcd_buffer), "S1:%03u S2:%03u", result_1, result_2);            
						LCD_Print(lcd_buffer);
						LCD_Send(0xC0, 0); 
            snprintf(lcd_buffer, sizeof(lcd_buffer), "PIR1:%d PIR2:%d   ", PIR_1, PIR_2);
            LCD_Print(lcd_buffer);
        }
				feedback_system(PIR_1, result_1, 0);
				feedback_system(PIR_2, result_2, 1);
    }
}



void USART1_IRQHandler(void)
{
    if (USART1->SR & (1 << 5)) 
    {
        uint8_t c = USART1->DR;

        static uint8_t rx_state = 0;
        static uint8_t sensor_detector = 0;
        static uint8_t high_byte = 0;
            
        if (rx_state == 0)
        {
            if (c == 0x02 || c == 0x03)
            {
                sensor_detector = c;
                rx_state = 1; 
            }
            else if (c == 0x11) {
                PIR_1 = 1;
                PIR_2 = 1;
            }
            else if (c == 0x10) {
                PIR_1 = 1;
                PIR_2 = 0;
            }
            else if (c == 0x01) {
                PIR_1 = 0;
                PIR_2 = 1;
            }
            else if (c == 0x00) {
                PIR_1 = 0;
                PIR_2 = 0;
            }
        }
        
        else if (rx_state == 1)
        {
            high_byte = c;
            rx_state = 2; 
        }
        
        else if (rx_state == 2)
        {
            uint16_t value = ((uint16_t)high_byte << 8) | c;

            if (value > 400)
            {
                value = 400;
            }

            if (sensor_detector == 0x02)
            {
                result_1 = value;
                new_data_1 = 1;
            }
            else if (sensor_detector == 0x03)
            {
                result_2 = value;
                new_data_2 = 1;
            }

            sensor_detector = 0;
            rx_state = 0;
        }
    }
}