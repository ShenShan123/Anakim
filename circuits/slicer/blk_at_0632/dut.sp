* Adapted from Analog Circuits SKY130. analogtobi_0632, core. See docs/blocks.md.
.subckt blk_at_0632 ib1 vb1 vdd vin1 vout1 vss
${prefix}1 vout1 n7 vss vss ${nmos} ${width}
${prefix}2 n7 ib1 vss vss ${nmos} ${width}
${prefix}3 ib1 ib1 vss vss ${nmos} ${width}
${prefix}4 n10 ib1 vss vss ${nmos} ${width}
${prefix}5 n6 vb1 n10 n8 ${nmos} ${width}
${prefix}6 n9 vin1 n10 n8 ${nmos} ${width}
${prefix}7 vout1 n7 vdd vdd ${pmos} ${mir}
${prefix}8 n7 n6 vdd vdd ${pmos} ${mir}
${prefix}9 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}10 n6 n9 vdd vdd ${pmos} ${mir}
.ends blk_at_0632
