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
    
    -- Parametrización automática usando Global_types
    constant TOTAL_E         : natural := N_ETAPAS(N_DATOS);
    constant LATENCIA_CICLOS : natural := N_DATOS + TOTAL_E;

    type t_test_array is array (0 to N_DATOS - 1) of std_logic_vector(N_BITS-1 downto 0);

    -- Función para generar N_DATOS desordenados de forma automática
    function generar_datos(offset : natural) return t_test_array is
        variable arr : t_test_array;
        variable val : natural;
    begin
        for i in 0 to N_DATOS - 1 loop
            -- Fórmula simple para generar valores distintos y desordenados según N_BITS
            val := ((N_DATOS - i) * 13 + offset) mod (2 ** N_BITS);
            arr(i) := std_logic_vector(to_unsigned(val, N_BITS));
        end loop;
        return arr;
    end function;

    constant TEST_DATA_1 : t_test_array := generar_datos(5);
    constant TEST_DATA_2 : t_test_array := generar_datos(20);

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

    -- Proceso de estímulos parametrizado por N_DATOS y TOTAL_E
    stim_process : process
    begin
        -- 1. Reset inicial (4 ciclos)
        reset    <= '1';
        valid_in <= '0';
        DATOS    <= (others => '0');
        wait for CLK_PERIOD * 3;
        reset <= '0';
        wait for CLK_PERIOD;

        -- 2. Inyectar Conjunto 1 (dura exactamente N_DATOS ciclos)
        valid_in <= '1';
        for i in 0 to N_DATOS - 1 loop
            DATOS <= TEST_DATA_1(i);
            wait for CLK_PERIOD;
        end loop;

        -- 3. Inyectar Conjunto 2 inmediatamente después (N_DATOS ciclos más)
        for i in 0 to N_DATOS - 1 loop
            DATOS <= TEST_DATA_2(i);
            wait for CLK_PERIOD;
        end loop;

        -- 4. Desactivar valid_in y esperar a que el pipeline se vacíe por completo
        valid_in <= '0';
        DATOS    <= (others => '0');
        wait for CLK_PERIOD * (TOTAL_E + 10);

        -- 5. Detener la simulación
        sim_done <= true;
        report "Simulación finalizada para N=" & integer'image(N_DATOS) & 
               " | Latencia teórica: " & integer'image(LATENCIA_CICLOS) & " ciclos." severity note;
        wait;
    end process;

    -- Monitor opcional: avisa en la consola cada vez que valid_out se pone en '1'
    monitor_process : process(clk)
    begin
        if rising_edge(clk) then
            if valid_out = '1' then
                report "valid_out = '1' detectado en t = " & time'image(now) severity note;
            end if;
        end if;
    end process;

end sim;