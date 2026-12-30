library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;

entity acc is
  port (clk : in bit; din : in signed(7 downto 0); raw : out signed(15 downto 0); sat : out signed(7 downto 0);
        mag, neg : out signed(15 downto 0));
end entity;

architecture rtl of acc is
  signal acc : signed(15 downto 0) := (others => '0');
begin
  process (clk) begin
    if rising_edge(clk) then acc <= acc + resize(din, 16); end if;
  end process;
  raw <= acc;
  sat <= to_signed(maximum(-128, minimum(127, to_integer(acc))), 8);
  mag <= to_signed(abs to_integer(acc), 16);
  neg <= to_signed(1, 16) when to_integer(acc) < 0 else to_signed(0, 16);
end architecture;

library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
entity saturatingaccumulatortest is end entity;
architecture test of saturatingaccumulatortest is
  signal clk : bit := '0'; signal din, sat : signed(7 downto 0) := (others => '0');
  signal raw, mag, neg : signed(15 downto 0);
  type samples_t is array (natural range <>) of integer;
  constant samples : samples_t := (100, 100, -50, -100, -100, 60, -120, -120);
begin
  a : entity work.acc port map (clk, din, raw, sat, mag, neg);
  clk <= not clk after 5 ns;
  process begin
    for i in samples'range loop
      din <= to_signed(samples(i), 8); wait until rising_edge(clk); wait for 1 ns;
    end loop;
    std.env.finish;
  end process;
end architecture;
