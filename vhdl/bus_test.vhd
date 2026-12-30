library ieee; use ieee.std_logic_1164.all;

entity tribus is
  port (en_a : in bit; a : in std_logic; en_b : in bit; b : in std_logic; \bus\ : out std_logic);
end entity;
architecture rtl of tribus is begin
  process (all) begin
    \bus\ <= 'Z';
    if en_a = '1' then \bus\ <= a; else \bus\ <= 'Z'; end if;
  end process;
  process (all) begin
    \bus\ <= 'Z';
    if en_b = '1' then \bus\ <= b; else \bus\ <= 'Z'; end if;
  end process;
end architecture;

library ieee; use ieee.std_logic_1164.all;
entity bustest is end entity;
architecture test of bustest is
  signal en_a, en_b : bit := '0'; signal a : std_logic := '1'; signal b : std_logic := '0'; signal w : std_logic;
begin
  d : entity work.tribus port map (en_a, a, en_b, b, w);
  process begin
    wait for 1 ns;
    en_a <= '1'; wait for 1 ns;
    en_a <= '0'; en_b <= '1'; wait for 1 ns;
    en_a <= '1'; wait for 1 ns;
    std.env.finish;
  end process;
end architecture;
