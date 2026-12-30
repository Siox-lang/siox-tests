library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
entity add1 is port (a : in unsigned(7 downto 0); y : out unsigned(7 downto 0)); end entity;
architecture rtl of add1 is begin y <= a + 1; end architecture;

library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
entity add2 is port (a : in unsigned(7 downto 0); y : out unsigned(7 downto 0)); end entity;
architecture rtl of add2 is
  signal mid : unsigned(7 downto 0);
begin
  s1 : entity work.add1 port map (a, mid);
  s2 : entity work.add1 port map (mid, y);
end architecture;

library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
entity hiertest is end entity;
architecture test of hiertest is
  signal a : unsigned(7 downto 0) := to_unsigned(10, 8); signal y : unsigned(7 downto 0);
begin
  dut : entity work.add2 port map (a, y);
  process begin wait for 1 ns; std.env.finish; end process;
end architecture;
