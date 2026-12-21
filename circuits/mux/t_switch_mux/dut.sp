.subckt inverter a y vdd vss
${prefix}1 y a vss vss ${nmos} ${width}
${prefix}2 y a vdd vdd ${pmos} ${width} M=2
.ends inverter

.subckt switch_cell a b en enb vdd vss
${prefix}1 a en mid vss ${nmos} ${width} M=2
${prefix}2 a enb mid vdd ${pmos} ${width} M=2
${prefix}3 mid en b vss ${nmos} ${width} M=2
${prefix}4 mid enb b vdd ${pmos} ${width} M=2
${prefix}5 mid enb vss vss ${nmos} ${width}
.ends switch_cell

.subckt t_switch_mux a b sel out vdd vss
Xdecode sel selb vdd vss inverter
Ra a sa 'rsk*1k'
Rb b sb 'rsk*1k'
Xa sa out selb sel vdd vss switch_cell
Xb sb out sel selb vdd vss switch_cell
Rl out vss 'rlk*1k'
Co out vss 'cpf*1p'
.ends t_switch_mux
