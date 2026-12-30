library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;

entity cdc is
  port (fast, slow : in bit; sampled, fcount : out unsigned(7 downto 0));
end entity;

architecture rtl of cdc is
  signal cnt, s : unsigned(7 downto 0) := (others => '0');
begin
  process (fast) begin if rising_edge(fast) then cnt <= cnt + 1; end if; end process;
  process (slow) begin if rising_edge(slow) then s <= cnt; end if; end process;
  sampled <= s; fcount <= cnt;
end architecture;

library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
entity cdctest is end entity;
architecture test of cdctest is
  signal fast : bit := '0'; signal slow : bit := '1'; signal sampled, fcount : unsigned(7 downto 0);
begin
  d : entity work.cdc port map (fast, slow, sampled, fcount);
  fast <= not fast after 2 ns;
  slow <= not slow after 5 ns;
  process begin wait for 31 ns; wait for 10 ns; std.env.finish; end process;
end architecture;
