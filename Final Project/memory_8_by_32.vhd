-- 8 By 32 Memory Array
library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_arith.all;
use ieee.std_logic_unsigned.all;

entity memory_8_by_32 is

Port(
	clk:		in std_logic;	
	Write_Enable: in std_logic;
	Read_Addr:	in std_logic_vector	(4 downto 0);
	Data_in: 	in std_logic_vector	(7 downto 0);
	Data_out: 	out std_logic_vector(7 downto 0));
	end memory_8_by_32;
	
	architecture behavior of memory_8_by_32 is
	type ram_type is array(0 to 31) of std_logic_vector(7 downto 0);
	--instructions / data go into memory here
	signal Z: ram_type:=("00011110",  --address 0
								"00111111",  -- ...
								"01011101", 
								"00111101",
								"00001111",
								"01000111",
								"00000111",
								"00101000",
								"00000110",
								"00010100",
								"00001101",
								"00000001",
								"01010100",
								"00101010",
								"01001010",
								"00101001",
								"00000000",
								"01000101",
								"01010101",
								"00001110",
								"01010100",
								"00101010",
								"01001010",
								"00101001",
								"00000000",
								"00000101",
								"01010101",
								"00101110",
								"00110100",
								"00101010",
								"00000001",
								"00000011"); --address 31
	Begin
	Process(clk,Read_Addr, Data_in, Write_Enable) 
	Begin
	--Read from memory
	if(clk'event and clk='1' and Write_Enable='0') then
	Data_out<=Z(conv_integer(Read_Addr));
	--Write to Memory
	elsif(clk'event and clk='1' and Write_Enable='1') then
	Z(conv_integer(Read_Addr))<=Data_in;
	end if;
	end process;
	end;