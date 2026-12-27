* Analog Circuits SKY130, analogtobi_1121. See docs/source-audit.md.
.subckt port_at_1121 vcont1 vdd vin1 vin2 vin3 vin4 vout1 vout2 vout3 vout4 vss
${prefix}1 vout2 vout3 vout4 vdd ${pmos} ${mir}
${prefix}2 vout1 vout4 vout3 vdd ${pmos} ${mir}
${prefix}3 vout4 vin3 vdd vdd ${pmos} ${mir}
${prefix}4 vout3 vin4 vdd vdd ${pmos} ${mir}
${prefix}5 vout2 vin1 vss vss ${nmos} ${width}
${prefix}6 vout2 vout1 vss vss ${nmos} ${width}
${prefix}7 vout1 vout2 vss vss ${nmos} ${width}
${prefix}8 vout1 vin2 vss vss ${nmos} ${width}
${prefix}9 vout4 vcont1 vout2 vss ${nmos} ${width}
${prefix}10 vout3 vcont1 vout1 vss ${nmos} ${width}
.ends port_at_1121
