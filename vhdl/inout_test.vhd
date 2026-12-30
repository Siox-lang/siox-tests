library ieee; use ieee.std_logic_1164.all;

entity pad is
  port (drive, en : in std_logic; pin : inout std_logic; sensed : out std_logic);
end entity;
architecture rtl of pad is begin
  pin <= drive when en = '1' else 'Z';
  sensed <= pin;
end architecture;

library ieee; use ieee.std_logic_1164.all;
entity tribus is
  port (da, ea, db, eb : in std_logic; sa, sb : out std_logic);
end entity;
architecture rtl of tribus is
  signal wire : std_logic;
begin
  a : entity work.pad port map (da, ea, wire, sa);
  b : entity work.pad port map (db, eb, wire, sb);
end architecture;

library ieee; use ieee.std_logic_1164.all;
entity bustest is end entity;
architecture test of bustest is
  signal da, ea, db, eb, sa, sb : std_logic;
begin
  dut : entity work.tribus port map (da, ea, db, eb, sa, sb);
  process begin
    da <= '1'; ea <= '1'; db <= '0'; eb <= 'Z'; wait for 1 ns;
    ea <= 'Z'; db <= '0'; eb <= '1'; wait for 1 ns;
    ea <= '1'; da <= '1'; eb <= '1'; db <= '0'; wait for 1 ns;
    std.env.finish;
  end process;
end architecture;
