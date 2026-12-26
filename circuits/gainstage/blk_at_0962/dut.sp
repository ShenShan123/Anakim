* Adapted from Analog Circuits SKY130. analogtobi_0962, core. See docs/blocks.md.
.subckt blk_at_0962 vb1 vb2 vdd vin1 vin2 vin3 vin4 vin5 vin6 vout1 vout2 vout3 vout4 vout5 vout6 vss
${prefix}1 vout6 vb2 vss vss ${nmos} ${width}
${prefix}2 vout5 vin5 vss vss ${nmos} ${width}
${prefix}3 vout4 vout4 vss vss ${nmos} ${width}
${prefix}4 vout3 vin3 vss vss ${nmos} ${width}
${prefix}5 vout1 vin1 vss vss ${nmos} ${width}
${prefix}6 vdd vdd vout1 vss ${nmos} ${width}
${prefix}7 vss vss vout2 vdd ${pmos} ${mir}
${prefix}8 vout6 vin6 vdd vdd ${pmos} ${mir}
${prefix}9 vout5 vb1 vdd vdd ${pmos} ${mir}
${prefix}10 vout4 vin4 vdd vdd ${pmos} ${mir}
${prefix}11 vout3 vout3 vdd vdd ${pmos} ${mir}
${prefix}12 vout2 vin2 vdd vdd ${pmos} ${mir}
.ends blk_at_0962
