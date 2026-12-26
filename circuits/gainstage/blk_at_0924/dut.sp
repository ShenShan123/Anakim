* Adapted from Analog Circuits SKY130. analogtobi_0924, core. See docs/blocks.md.
.subckt blk_at_0924 ib1 ib2 vb1 vcm1 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vss vout1 ib2 vdd ${pmos} ${mir}
${prefix}2 n10 vcm1 ib2 vdd ${pmos} ${mir}
${prefix}3 n10 vcm1 ib1 vdd ${pmos} ${mir}
${prefix}4 vss vout2 ib1 vdd ${pmos} ${mir}
${prefix}5 vout1 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 vout2 vb1 vdd vdd ${pmos} ${mir}
${prefix}7 n10 n10 vss vss ${nmos} ${width}
${prefix}8 vout2 vin2 n11 vss ${nmos} ${width}
${prefix}9 vout1 vin1 n11 vss ${nmos} ${width}
${prefix}10 n11 n10 vss vss ${nmos} ${width}
.ends blk_at_0924
