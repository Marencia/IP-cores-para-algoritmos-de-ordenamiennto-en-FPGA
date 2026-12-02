library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.Global_types.ALL;

entity tb_B_N_S_SERIE is
end tb_B_N_S_SERIE;

architecture sim of tb_B_N_S_SERIE is

    signal clk       : std_logic := '0';
    signal reset     : std_logic := '1';
    signal valid_in  : std_logic := '0';
    signal DATOS     : std_logic_vector(N_BITS-1 downto 0) := (others => '0');
    signal SALIDA    : VEC_DATOS;
    signal valid_out : std_logic;
    signal sim_done  : boolean := false;

    constant CLK_PERIOD : time := 10 ns;

    type t_test_array is array (0 to 15) of std_logic_vector(N_BITS-1 downto 0);
    
    -- Primer conjunto de 16 números
    constant TEST_DATA_1 : t_test_array := (
        std_logic_vector(to_unsigned(45, N_BITS)), std_logic_vector(to_unsigned(12, N_BITS)),
        std_logic_vector(to_unsigned(89, N_BITS)), std_logic_vector(to_unsigned(3,  N_BITS)),
        std_logic_vector(to_unsigned(76, N_BITS)), std_logic_vector(to_unsigned(23, N_BITS)),
        std_logic_vector(to_unsigned(1,  N_BITS)), std_logic_vector(to_unsigned(99, N_BITS)),
        std_logic_vector(to_unsigned(54, N_BITS)), std_logic_vector(to_unsigned(32, N_BITS)),
        std_logic_vector(to_unsigned(11, N_BITS)), std_logic_vector(to_unsigned(88, N_BITS)),
        std_logic_vector(to_unsigned(65, N_BITS)), std_logic_vector(to_unsigned(4,  N_BITS)),
        std_logic_vector(to_unsigned(33, N_BITS)), std_logic_vector(to_unsigned(7,  N_BITS))
    );

    -- Segundo conjunto de 16 números
    constant TEST_DATA_2 : t_test_array := (
        std_logic_vector(to_unsigned(200, N_BITS)), std_logic_vector(to_unsigned(15, N_BITS)),
        std_logic_vector(to_unsigned(140, N_BITS)), std_logic_vector(to_unsigned(5,  N_BITS)),
        std_logic_vector(to_unsigned(250, N_BITS)), std_logic_vector(to_unsigned(60, N_BITS)),
        std_logic_vector(to_unsigned(18,  N_BITS)), std_logic_vector(to_unsigned(90, N_BITS)),
        std_logic_vector(to_unsigned(110, N_BITS)), std_logic_vector(to_unsigned(2,  N_BITS)),
        std_logic_vector(to_unsigned(77,  N_BITS)), std_logic_vector(to_unsigned(42, N_BITS)),
        std_logic_vector(to_unsigned(199, N_BITS)), std_logic_vector(to_unsigned(8,  N_BITS)),
        std_logic_vector(to_unsigned(130, N_BITS)), std_logic_vector(to_unsigned(25, N_BITS))
    );

begin

    uut: entity work.B_N_S_SERIE
        port map (
            clk       => clk,
            reset     => reset,
            valid_in  => valid_in,
            DATOS     => DATOS,
            SALIDA    => SALIDA,
            valid_out => valid_out
        );

    -- Generador de reloj controlado por sim_done
    clk_process : process
    begin
        while not sim_done loop
            clk <= '0';
            wait for CLK_PERIOD / 2;
            clk <= '1';
            wait for CLK_PERIOD / 2;
        end loop;
        wait;
    end process;

    -- Proceso de estímulos (1000 ns en total)
    stim_process : process
    begin
        -- 1. Reset inicial (40 ns)
        reset    <= '1';
        valid_in <= '0';
        DATOS    <= (others => '0');
        wait for CLK_PERIOD * 3;
        reset <= '0';
        wait for CLK_PERIOD;

        -- 2. Inyectar Conjunto 1 (160 ns) con valid_in activo
        valid_in <= '1';
        for i in 0 to 15 loop
            DATOS <= TEST_DATA_1(i);
            wait for CLK_PERIOD;
        end loop;

        -- 3. Inyectar Conjunto 2 inmediatamente después (160 ns)
        for i in 0 to 15 loop
            DATOS <= TEST_DATA_2(i);
            wait for CLK_PERIOD;
        end loop;

        -- 4. Desactivar valid_in y esperar hasta completar los 1000 ns
        valid_in <= '0';
        DATOS    <= (others => '0');
        wait for CLK_PERIOD * 64;

        -- 5. Detener la simulación limpiamente
        sim_done <= true;
        assert false report "Simulación de 1000 ns finalizada." severity note;
        wait;
    end process;

end sim;