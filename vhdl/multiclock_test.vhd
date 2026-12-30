library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;

entity dual is
  port (cf, cs : in bit; a, b : out unsigned(7 downto 0));
end entity;

architecture rtl of dual is
  signal va, vb : unsigned(7 downto 0) := (others => '0');
begin
  process (cf) begin if rising_edge(cf) then va <= va + 1; end if; end process;
  process (cs) begin if rising_edge(cs) then vb <= vb + 1; end if; end process;
  a <= va; b <= vb;
end architecture;

library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
entity m is end entity;
architecture test of m is
  signal cf, cs : bit := '0'; signal a, b : unsigned(7 downto 0);
begin
  d : entity work.dual port map (cf, cs, a, b);
  cf <= not cf after 2 ns;
  cs <= not cs after 5 ns;
  process begin wait for 40 ns; std.env.finish; end process;
end architecture;
