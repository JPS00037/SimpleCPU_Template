-- Simple CPU template
-- This is the top-level entity in your project

library ieee;
use ieee.std_logic_1164.all;

entity SimpleCPU_Template is

port (
    clk : in std_logic;

    pcOut : out std_logic_vector(7 downto 0);
    marOut : out std_logic_vector(7 downto 0);
    irOutput : out std_logic_vector(7 downto 0);
    mdriOutput : out std_logic_vector(7 downto 0);
    mdroOutput : out std_logic_vector(7 downto 0);
    aOut : out std_logic_vector(7 downto 0);
    incrementOut : out std_logic
);

end SimpleCPU_Template;


architecture behavior of SimpleCPU_Template is

-- Initialize memory component
component memory_8_by_32
port (
    clk : in std_logic;
    Write_Enable : in std_logic;
    Read_Addr : in std_logic_vector(4 downto 0);
    Data_in : in std_logic_vector(7 downto 0);
    Data_out : out std_logic_vector(7 downto 0)
);
end component;


-- Initialize ALU
component alu
port (
    A : in std_logic_vector(7 downto 0);
    B : in std_logic_vector(7 downto 0);
    AluOp : in std_logic_vector(2 downto 0);
    output : out std_logic_vector(7 downto 0)
);
end component;


-- Initialize registers
component reg
port (
    input : in std_logic_vector(7 downto 0);
    output : out std_logic_vector(7 downto 0);
    clk : in std_logic;
    load : in std_logic
);
end component;


-- Initialize Program Counter
component ProgramCounter
port (
    increment : in std_logic;
    clk : in std_logic;
    output : out std_logic_vector(7 downto 0)
);
end component;


-- Initialize multiplexer
component TwoToOneMux
port (
    A : in std_logic_vector(7 downto 0);
    B : in std_logic_vector(7 downto 0);
    address : in std_logic;
    output : out std_logic_vector(7 downto 0)
);
end component;


-- Initialize seven segment decoder
component sevenseg
port (
    i : in std_logic_vector(3 downto 0);
    o : out std_logic_vector(7 downto 0)
);
end component;


-- Initialize Control Unit
component ControlUnit
port (
    OpCode : in std_logic_vector(2 downto 0);
    clk : in std_logic;
    ToALoad : out std_logic;
    ToMarLoad : out std_logic;
    ToIrLoad : out std_logic;
    ToMdriLoad : out std_logic;
    ToMdroLoad : out std_logic;
    ToPcIncrement : out std_logic;
    ToMarMux : out std_logic;
    ToRamWriteEnable : out std_logic;
    ToAluOp : out std_logic_vector(2 downto 0)
);
end component;


-- RAM connections
signal ramDataOutToMdri : std_logic_vector(7 downto 0);

signal marToRamReadAddr : std_logic_vector(4 downto 0);
signal mdroToRamDataIn : std_logic_vector(7 downto 0);


-- MAR multiplexer connections
signal pcToMarMux : std_logic_vector(7 downto 0);
signal muxToMar : std_logic_vector(7 downto 0);


-- MAR register output
signal marRegisterOut : std_logic_vector(7 downto 0);


-- MDRI connections
signal mdriOut : std_logic_vector(7 downto 0);


-- IR connection
signal irOut : std_logic_vector(7 downto 0);


-- ALU and accumulator connections
signal aluOut : std_logic_vector(7 downto 0);
signal aToAluB : std_logic_vector(7 downto 0);


-- Control Unit connections
signal cuToALoad : std_logic;
signal cuToMarLoad : std_logic;
signal cuToIrLoad : std_logic;
signal cuToMdriLoad : std_logic;
signal cuToMdroLoad : std_logic;
signal cuToPcIncrement : std_logic;
signal cuToMarMux : std_logic;
signal cuToRamWriteEnable : std_logic;
signal cuToAluOp : std_logic_vector(2 downto 0);


begin


-- RAM
Map_Memory: memory_8_by_32
port map (
    clk => clk,
    Write_Enable => cuToRamWriteEnable,
    Read_Addr => marToRamReadAddr,
    Data_in => mdroToRamDataIn,
    Data_out => ramDataOutToMdri
);


-- Accumulator
Map_Accumulator: reg
port map (
    input => aluOut,
    output => aToAluB,
    clk => clk,
    load => cuToALoad
);


-- ALU
Map_ALU: alu
port map (
    A => mdriOut,
    B => aToAluB,
    AluOp => cuToAluOp,
    output => aluOut
);


-- Program Counter
Map_PC: ProgramCounter
port map (
    increment => cuToPcIncrement,
    clk => clk,
    output => pcToMarMux
);


-- Instruction Register
Map_IR: reg
port map (
    input => mdriOut,
    output => irOut,
    clk => clk,
    load => cuToIrLoad
);


-- MAR Multiplexer
Map_MUX: TwoToOneMux
port map (
    A => pcToMarMux,
    B => "000" & irOut(4 downto 0),
    address => cuToMarMux,
    output => muxToMar
);


-- Memory Address Register
Map_MAR: reg
port map (
    input => muxToMar,
    output => marRegisterOut,
    clk => clk,
    load => cuToMarLoad
);


-- Connect MAR to RAM address
marToRamReadAddr <= marRegisterOut(4 downto 0);


-- Memory Data Register Input
Map_MDRI: reg
port map (
    input => ramDataOutToMdri,
    output => mdriOut,
    clk => clk,
    load => cuToMdriLoad
);


-- Memory Data Register Output
Map_MDRO: reg
port map (
    input => aluOut,
    output => mdroToRamDataIn,
    clk => clk,
    load => cuToMdroLoad
);


-- Control Unit
Map_CU: ControlUnit
port map (
    OpCode => irOut(7 downto 5),
    clk => clk,
    ToALoad => cuToALoad,
    ToMarLoad => cuToMarLoad,
    ToIrLoad => cuToIrLoad,
    ToMdriLoad => cuToMdriLoad,
    ToMdroLoad => cuToMdroLoad,
    ToPcIncrement => cuToPcIncrement,
    ToMarMux => cuToMarMux,
    ToRamWriteEnable => cuToRamWriteEnable,
    ToAluOp => cuToAluOp
);


-- FPGA OUTPUT CONNECTIONS

pcOut <= pcToMarMux;

marOut <= marRegisterOut;

irOutput <= irOut;

mdriOutput <= mdriOut;

mdroOutput <= mdroToRamDataIn;

aOut <= aToAluB;

incrementOut <= cuToPcIncrement;


end behavior;
