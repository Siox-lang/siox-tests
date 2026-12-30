library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;

entity spimaster is
  port (clk, start : in bit; tx : in unsigned(7 downto 0); miso : in unsigned(0 downto 0);
        mosi : out unsigned(0 downto 0); rx : out unsigned(7 downto 0); busy : out std_logic);
end entity;

architecture rtl of spimaster is
  signal shift_tx, shift_rx : unsigned(7 downto 0) := (others => '0');
  signal bits : unsigned(3 downto 0) := (others => '0');
  signal running : bit := '0';
begin
  process (clk) begin
    if rising_edge(clk) then
      if running = '1' then
        shift_rx <= shift_left(shift_rx, 1) or resize(miso, 8);
        shift_tx <= shift_left(shift_tx, 1);
        bits <= bits + 1;
        if bits = 7 then running <= '0'; end if;
      elsif start = '1' then
        shift_tx <= tx; bits <= (others => '0'); running <= '1';
      end if;
    end if;
  end process;
  mosi <= resize(shift_right(shift_tx, 7), 1);
  rx <= shift_rx;
  busy <= '1' when running = '1' else '0';
end architecture;

library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
entity spiloopback is
  port (clk, start : in bit; tx : in unsigned(7 downto 0); rx : out unsigned(7 downto 0); busy : out std_logic);
end entity;
architecture rtl of spiloopback is
  signal wire : unsigned(0 downto 0);
begin
  m : entity work.spimaster port map (clk, start, tx, wire, wire, rx, busy);
end architecture;

library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
entity spitest is end entity;
architecture test of spitest is
  signal clk, start : bit := '0';
  signal tx : unsigned(7 downto 0) := (others => '0');
  signal rx : unsigned(7 downto 0); signal busy : std_logic;
begin
  d : entity work.spiloopback port map (clk, start, tx, rx, busy);
  clk <= not clk after 5 ns;
  process begin
    tx <= to_unsigned(165, 8); start <= '1'; wait for 10 ns;
    start <= '0'; wait for 80 ns;
    std.env.finish;
  end process;
end architecture;
