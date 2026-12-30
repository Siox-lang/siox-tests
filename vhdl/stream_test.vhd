-- NVC does not dump: streamtest.dut.c.s
-- (a record input that is the same signal as `wire`)
library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
package stream_pkg is
  type stream is record valid : std_logic; data : unsigned(7 downto 0); end record;
end package;

library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all; use work.stream_pkg.all;
entity producer is port (s : out stream); end entity;
architecture rtl of producer is begin
  s.valid <= '1';
  s.data <= to_unsigned(42, 8);
end architecture;

library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all; use work.stream_pkg.all;
entity consumer is port (s : in stream; got : out unsigned(7 downto 0)); end entity;
architecture rtl of consumer is begin
  got <= s.data when s.valid = '1' else (others => '0');
end architecture;

library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all; use work.stream_pkg.all;
entity link is port (got : out unsigned(7 downto 0)); end entity;
architecture rtl of link is
  signal wire : stream;
begin
  p : entity work.producer port map (wire);
  c : entity work.consumer port map (wire, got);
end architecture;

library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
entity streamtest is end entity;
architecture test of streamtest is
  signal got : unsigned(7 downto 0);
begin
  dut : entity work.link port map (got);
  process begin wait for 1 ns; std.env.finish; end process;
end architecture;
