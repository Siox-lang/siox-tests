library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;

entity decoder is
  port (insn : in unsigned(31 downto 0); opcode : out unsigned(6 downto 0); rd : out unsigned(4 downto 0);
        funct3 : out unsigned(2 downto 0); rs1, rs2 : out unsigned(4 downto 0); funct7 : out unsigned(6 downto 0));
end entity;

architecture rtl of decoder is begin
  opcode <= resize(insn and to_unsigned(127, 32), 7);
  rd     <= resize(shift_right(insn, 7) and to_unsigned(31, 32), 5);
  funct3 <= resize(shift_right(insn, 12) and to_unsigned(7, 32), 3);
  rs1    <= resize(shift_right(insn, 15) and to_unsigned(31, 32), 5);
  rs2    <= resize(shift_right(insn, 20) and to_unsigned(31, 32), 5);
  funct7 <= resize(shift_right(insn, 25) and to_unsigned(127, 32), 7);
end architecture;

library ieee; use ieee.std_logic_1164.all; use ieee.numeric_std.all;
entity decodetest is end entity;
architecture test of decodetest is
  signal insn : unsigned(31 downto 0) := (others => '0');
begin
  d : entity work.decoder port map (insn, open, open, open, open, open, open);
  process begin
    insn <= x"00100293"; wait for 1 ns;
    insn <= to_unsigned(2130355, 32); wait for 1 ns;
    insn <= to_unsigned(1075872179, 32); wait for 1 ns;
    std.env.finish;
  end process;
end architecture;
