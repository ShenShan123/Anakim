* Adapted from Analog Circuits SKY130. analogtobi_0977, core. See docs/blocks.md.
.subckt blk_at_0977 vb1 vb2 vdd vin1 vin2 vin3 vin4 vin5 vin6 vout1 vout2 vout3 vout4 vout5 vout6 vss
${prefix}1 vout5 vb1 vss vss ${nmos} ${width}
${prefix}2 vdd vin5 vout5 vss ${nmos} ${width}
${prefix}3 vdd vdd vout4 vss ${nmos} ${width}
${prefix}4 vdd vin3 vout3 vss ${nmos} ${width}
${prefix}5 vout1 vout1 vss vss ${nmos} ${width}
${prefix}6 vdd vin1 vout1 vss ${nmos} ${width}
${prefix}7 vss vin6 vout6 vdd ${pmos} ${mir}
${prefix}8 vout6 vb2 vdd vdd ${pmos} ${mir}
${prefix}9 vss vin4 vout4 vdd ${pmos} ${mir}
${prefix}10 vss vss vout3 vdd ${pmos} ${mir}
${prefix}11 vss vin2 vout2 vdd ${pmos} ${mir}
${prefix}12 vout2 vout2 vdd vdd ${pmos} ${mir}
.ends blk_at_0977
