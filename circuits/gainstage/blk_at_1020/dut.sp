* Adapted from Analog Circuits SKY130. analogtobi_1020, core. See docs/blocks.md.
.subckt blk_at_1020 ib1 ib2 vdd vin1 vin2 vout1 vout2 vout3 vout4 vss
${prefix}1 n10 vin2 ib1 vdd ${pmos} ${mir}
${prefix}2 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}3 ib1 n11 vdd vdd ${pmos} ${mir}
${prefix}4 vout4 vin2 ib1 vdd ${pmos} ${mir}
${prefix}5 vout3 vin1 ib1 vdd ${pmos} ${mir}
${prefix}6 ib2 n10 vss vss ${nmos} ${width}
${prefix}7 n11 vin1 ib2 vss ${nmos} ${width}
${prefix}8 n10 n10 vss vss ${nmos} ${width}
${prefix}9 vout2 vin2 ib2 vdd ${nmos} ${width}
${prefix}10 vout1 vin1 ib2 vdd ${nmos} ${width}
.ends blk_at_1020
