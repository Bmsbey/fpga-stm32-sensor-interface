library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_baud_rate_generator is
-- Testbench'in fiziksel dünyayla bağlantısı olmadığı için port bloğu boştur
end tb_baud_rate_generator;

architecture Behavior of tb_baud_rate_generator is
    -- 1. Test edilecek modülü (UUT - Unit Under Test) tanıtıyoruz
    component baud_rate_generator
        Port(
            clk      : in std_logic;
            baud_out : out std_logic
        );
    end component;

    -- 2. Modüle bağlanacak kablolar (sinyaller)
    signal clk      : std_logic := '0';
    signal baud_out : std_logic;

    -- 100 MHz saat sinyali periyodu (Basys 3 için)
    constant clk_period : time := 10 ns;

begin
    -- 3. Modülü sahaya indirip kabloları bağlıyoruz (Port Map)
    uut: baud_rate_generator Port Map (
        clk      => clk,
        baud_out => baud_out
    );

    -- 4. Suni saat (Clock) sinyali üretici
    clk_process :process
    begin
        clk <= '0';
        wait for clk_period/2; -- 5 ns bekle
        clk <= '1';
        wait for clk_period/2; -- 5 ns bekle
    end process;

    -- 5. Test Senaryosu
    stim_proc: process
    begin
        -- Modülümüz dışarıdan veri beklemiyor, sadece saat sinyaliyle çalışıyor.
        -- Bu yüzden simülasyonu çalıştırıp dalga formunda (waveform) baud_out'un 
        -- her 868 clock'ta (yaklaşık 8.68 mikrosaniye) bir '1' olduğunu gözlemleyeceğiz.
        wait for 100 us; -- Simülasyonun bir süre akmasına izin ver
        wait;            -- Simülasyonu durdur
    end process;
end Behavior;






-- ==============================================================================
-- VHDL TESTBENCH (TB) YAZMA ADIMLARI
-- ==============================================================================
--
-- ADIM 1: KÜTÜPHANELERİ EKLE
-- Normal koddaki gibi IEEE kütüphanelerini çağır (library IEEE; use ...).
--
-- ADIM 2: BOŞ ENTITY OLUŞTUR
-- Testbench dış dünyaya bağlanmadığı için entity içine Port() yazılmaz, 
-- tamamen boş bırakılır (entity tb_isim is end tb_isim;).
--
-- ADIM 3: TEST EDİLECEK MODÜLÜ (COMPONENT) TANIT
-- Asıl yazdığın kodun entity kısmını kopyala, architecture ile begin arasına 
-- 'component' kelimesiyle yapıştır. Bu, "ben bu modülü test edeceğim" demektir.
--
-- ADIM 4: İÇ SİNYALLERİ (SIGNAL) TANIMLA
-- Component'in giriş ve çıkış bacaklarına bağlamak için sahte kablolar 
-- (signal) oluştur. 
-- ÖNEMLİ KURAL: Giriş (in) olan sinyallere kesinlikle bir başlangıç değeri 
-- ata (örneğin := '0'). Çıkışlara (out) değer atama.
--
-- ADIM 5: MODÜLÜ SAHAYA İNDİR VE KABLOLARI BAĞLA (PORT MAP)
-- Begin'den sonra asıl modülünü çağır (UUT: modul_isim port map (...)). 
-- Modülün portlarını, Adım 4'te yarattığın iç sinyallerle (=>) eşleştir.
--
-- ADIM 6: CLOCK ÜRETİCİ (CLOCK PROCESS) YAZ
-- Sistemin bir clock sinyali varsa, periyodik olarak 0 ve 1 üreten bir 
-- process yaz. Bu process'in içine wait for komutuyla periyodun yarısı 
-- kadar bekleme süresi koy. (Sürekli arka planda çalışır).
--
-- ADIM 7: TEST SENARYOSU (STIMULUS PROCESS) OLUŞTUR
-- Başka bir process aç. Bu senin test alanındır.
-- Giriş sinyallerine sırasıyla değerler ata ve aralarına 'wait for X ns;' 
-- koyarak zamanın geçmesini sağla. (Sentezlenemez kod olan wait for sadece 
-- burada kullanılır).
--
-- ADIM 8: SİMÜLASYONU DURDUR
-- Stimulus process'inin en sonuna, test bittikten sonra döngünün başa 
-- sarmasını engellemek için tek kelimelik 'wait;' komutunu koy ve process'i bitir.
--
-- ==============================================================================