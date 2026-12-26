* Adapted from Analog Circuits SKY130. analogtobi_0927, core. See docs/blocks.md.
.subckt blk_at_0927 vb1 vb2 vb3 vcm1 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}2 vout2 vb1 vdd vdd ${pmos} ${mir}
${prefix}3 n12 vin2 n11 vdd ${pmos} ${mir}
${prefix}4 n10 vin1 n11 vdd ${pmos} ${mir}
${prefix}5 vout1 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 n11 n15 vdd vdd ${pmos} ${mir}
${prefix}7 n14 vb3 vss vss ${nmos} ${width}
${prefix}8 n15 vout2 n14 vss ${nmos} ${width}
${prefix}9 vdd vcm1 n14 vss ${nmos} ${width}
${prefix}10 n13 vb3 vss vss ${nmos} ${width}
${prefix}11 vdd vcm1 n13 vss ${nmos} ${width}
${prefix}12 n15 vout1 n13 vss ${nmos} ${width}
${prefix}13 vout1 n12 vss vss ${nmos} ${width}
${prefix}14 n12 vb2 vss vss ${nmos} ${width}
${prefix}15 n10 vb2 vss vss ${nmos} ${width}
${prefix}16 vout2 n10 vss vss ${nmos} ${width}
C17 n12 vout1 1p
C18 n10 vout2 1p
.ends blk_at_0927
