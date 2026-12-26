* Adapted from Analog Circuits SKY130. analogtobi_0336, core. See docs/blocks.md.
.subckt blk_at_0336 ib1 ib2 vb1 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout1 vin2 ib2 vdd ${pmos} ${mir}
${prefix}2 vout2 vin1 ib2 vdd ${pmos} ${mir}
${prefix}3 n10 vin2 ib1 vdd ${pmos} ${mir}
${prefix}4 vout2 vb1 vdd vdd ${pmos} ${mir}
${prefix}5 n9 vin1 ib1 vdd ${pmos} ${mir}
${prefix}6 vout1 vb1 vdd vdd ${pmos} ${mir}
${prefix}7 vout2 n10 vss vss ${nmos} ${width}
${prefix}8 n10 vb1 vss vss ${nmos} ${width}
${prefix}9 n9 vb1 vss vss ${nmos} ${width}
${prefix}10 vout1 n9 vss vss ${nmos} ${width}
.ends blk_at_0336
