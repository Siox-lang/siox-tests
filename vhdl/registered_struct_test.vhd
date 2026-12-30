library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
package entry_pkg is
  type entry is record tag : unsigned(3 downto 0); data : unsigned(7 downto 0); end record;
  type entries is array (natural range <>) of entry;
end package;

library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all; use work.entry_pkg.all;
entity stage is
  port (clk, en : in bit; tagin : in unsigned(3 downto 0); datain : in unsigned(7 downto 0);
        tagout : out unsigned(3 downto 0); dataout : out unsigned(7 downto 0));
end entity;
architecture rtl of stage is
  signal held : entry := (x"0", x"00");
begin
  process (clk) begin
    if rising_edge(clk) then
      if en = '1' then held <= (tagin, datain); end if;
    end if;
  end process;
  tagout <= held.tag; dataout <= held.data;
end architecture;

library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all; use work.entry_pkg.all;
entity slots is
  port (clk, sel : in bit; tagin : in unsigned(3 downto 0); datain : in unsigned(7 downto 0);
        d0 : out unsigned(7 downto 0); t0 : out unsigned(3 downto 0);
        d1 : out unsigned(7 downto 0); t1 : out unsigned(3 downto 0));
end entity;
architecture rtl of slots is
  signal mem : entries(0 to 1) := (others => (x"0", x"00"));
begin
  process (clk) begin
    if rising_edge(clk) then
      if sel = '1' then mem(1) <= (tagin, datain); else mem(0) <= (tagin, datain); end if;
    end if;
  end process;
  t0 <= mem(0).tag; d0 <= mem(0).data;
  t1 <= mem(1).tag; d1 <= mem(1).data;
end architecture;

library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all; use work.entry_pkg.all;
entity filled is
  generic (n : integer);
  port (clk : in bit; base : in unsigned(7 downto 0); at0, at2 : out unsigned(7 downto 0);
        tag2 : out unsigned(3 downto 0); picked : out unsigned(7 downto 0); pickedtag : out unsigned(3 downto 0));
end entity;
architecture rtl of filled is
  signal mem, slot : entries(0 to 2);
begin
  process (clk) begin
    if rising_edge(clk) then
      for i in 0 to 2 loop mem(i) <= (to_unsigned(i, 4), base + to_unsigned(i, 8)); end loop;
    end if;
  end process;
  at0 <= mem(0).data; at2 <= mem(2).data; tag2 <= mem(2).tag;
  process (clk) begin
    if rising_edge(clk) then slot(n) <= (to_unsigned(5, 4), to_unsigned(77, 8)); end if;
  end process;
  picked <= slot(2).data; pickedtag <= slot(2).tag;
end architecture;

library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
entity registeredstructtest is end entity;
architecture test of registeredstructtest is
  signal clk, en : bit := '0'; signal ti : unsigned(3 downto 0) := x"0"; signal di : unsigned(7 downto 0) := x"00";
begin
  s : entity work.stage port map (clk, en, ti, di, open, open);
  clk <= not clk after 5 ns;
  process begin
    ti <= to_unsigned(7, 4); di <= to_unsigned(99, 8); wait until rising_edge(clk); wait for 1 ns;
    en <= '1'; ti <= to_unsigned(5, 4); di <= to_unsigned(200, 8); wait until rising_edge(clk); wait for 1 ns;
    ti <= to_unsigned(9, 4); di <= to_unsigned(17, 8); wait until rising_edge(clk); wait for 1 ns;
    en <= '0'; ti <= to_unsigned(1, 4); di <= to_unsigned(2, 8); wait until rising_edge(clk); wait for 1 ns;
    std.env.finish;
  end process;
end architecture;

library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
entity registeredstructarraytest is end entity;
architecture test of registeredstructarraytest is
  signal clk, sel : bit := '0'; signal ti : unsigned(3 downto 0) := x"0"; signal di : unsigned(7 downto 0) := x"00";
begin
  s : entity work.slots port map (clk, sel, ti, di, open, open, open, open);
  clk <= not clk after 5 ns;
  process begin
    sel <= '0'; ti <= to_unsigned(3, 4); di <= to_unsigned(33, 8); wait until rising_edge(clk); wait for 1 ns;
    sel <= '1'; ti <= to_unsigned(6, 4); di <= to_unsigned(66, 8); wait until rising_edge(clk); wait for 1 ns;
    std.env.finish;
  end process;
end architecture;

library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
entity registeredstructindextest is end entity;
architecture test of registeredstructindextest is
  signal clk : bit := '0'; signal base : unsigned(7 downto 0) := to_unsigned(100, 8);
begin
  f : entity work.filled generic map (2) port map (clk, base, open, open, open, open, open);
  clk <= not clk after 5 ns;
  process begin wait until rising_edge(clk); wait for 1 ns; std.env.finish; end process;
end architecture;
