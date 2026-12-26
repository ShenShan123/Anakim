* Adapted from Analog Circuits SKY130. analogtobi_1018, core. See docs/blocks.md.
.subckt blk_at_1018 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 n8 vb1 n9 vdd ${pmos} ${mir}
${prefix}2 n6 vb1 n10 vdd ${pmos} ${mir}
${prefix}3 n9 vin1 n7 vdd ${pmos} ${mir}
${prefix}4 n10 vin2 n7 vdd ${pmos} ${mir}
${prefix}5 vout1 n11 vdd vdd ${pmos} ${mir}
${prefix}6 n7 n11 vdd vdd ${pmos} ${mir}
${prefix}7 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}8 vout1 n8 vss vss ${nmos} ${width}
${prefix}9 n6 n6 vss vss ${nmos} ${width}
${prefix}10 n8 n6 vss vss ${nmos} ${width}
${prefix}11 n11 vb1 vss vss ${nmos} ${width}
C12 vout1 n9 1p
.ends blk_at_1018
