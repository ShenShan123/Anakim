* Adapted from Analog Circuits SKY130. analogtobi_0929, core. See docs/blocks.md.
.subckt blk_at_0929 vb1 vb2 vb3 vb4 vcm1 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout2 vb4 n14 vdd ${pmos} ${mir}
${prefix}2 vout1 vb4 n15 vdd ${pmos} ${mir}
${prefix}3 n14 vb2 vdd vdd ${pmos} ${mir}
${prefix}4 n15 vb2 vdd vdd ${pmos} ${mir}
${prefix}5 n13 vin2 n11 vdd ${pmos} ${mir}
${prefix}6 n12 vin1 n11 vdd ${pmos} ${mir}
${prefix}7 n11 vb1 vdd vdd ${pmos} ${mir}
${prefix}8 n13 vcm1 vss vss ${nmos} ${width}
${prefix}9 n12 vcm1 vss vss ${nmos} ${width}
${prefix}10 vout2 vb3 n13 vss ${nmos} ${width}
${prefix}11 vout1 vb3 n12 vss ${nmos} ${width}
.ends blk_at_0929
