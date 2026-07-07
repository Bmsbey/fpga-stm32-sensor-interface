library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_ultrasonic is
-- Testbench modüllerinin dış dünyaya kapısı (Port) olmaz.
end tb_ultrasonic;

architecture behavior of tb_ultrasonic is

    -- Test edilecek ana modülü (UUT - Unit Under Test) çağırıyoruz
    component ultrasonic_sensor
    Port ( clk      : in std_logic;
           echo     : in std_logic;
           trig     : out std_logic;
           distance : out std_logic_vector(15 downto 0));
    end component;

    -- Sinyaller (Kablolar)
    signal clk      : std_logic := '0';
    signal echo     : std_logic := '0';
    signal trig     : std_logic;
    signal distance : std_logic_vector(15 downto 0);

    -- Basys 3 osilatör hızı (100 MHz = 10 ns periyot)
    constant clk_period : time := 10 ns;

begin

    -- Modülü testbench içine bağlıyoruz
    uut: ultrasonic_sensor PORT MAP (
          clk      => clk,
          echo     => echo,
          trig     => trig,
          distance => distance
        );

    -- 1. SAAT (CLOCK) ÜRETECİ (Sonsuza kadar 100 MHz üretir)
    clk_process :process
    begin
        clk <= '0';
        wait for clk_period/2;
        clk <= '1';
        wait for clk_period/2;
    end process;

    -- 2. SENARYO: SENSÖRÜ TAKLİT ET (ECHO ÜRETECİ)
    stim_proc: process
    begin
        -- BAŞLANGIÇ BEKLEMESİ
        -- Sensörün ilk 60ms'lik IDLE (dinlenme) süresini atlamasını bekle
        wait until falling_edge(trig); 
        
        -- Sesin üretilip havaya yayılması için geçen mikrosaniyelik gecikme
        wait for 200 us;
        
        ------------------------------------------------------------
        -- 1. TEST: 10 CM MESAFE SİMÜLASYONU
        -- Formül: 10 cm * 58 us/cm = 580 us yankı süresi
        ------------------------------------------------------------
        echo <= '1';           -- Yankı geri dönmeye başladı
        wait for 580 us;       -- Havada geçen süre (10 cm için)
        echo <= '0';           -- Yankı kesildi
        
        -- İkinci ölçüm için bir sonraki tetiği (trig) bekle
        wait until falling_edge(trig);
        wait for 200 us;
        
        ------------------------------------------------------------
        -- 2. TEST: 25 CM MESAFE SİMÜLASYONU
        -- Formül: 25 cm * 58 us/cm = 1450 us yankı süresi
        ------------------------------------------------------------
        echo <= '1';
        wait for 1450 us;
        echo <= '0';
        
        -- Simülasyonu bitir (Sonsuza kadar bekle)
        wait;
    end process;

end behavior;