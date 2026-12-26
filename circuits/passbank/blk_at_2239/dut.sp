* Adapted from Analog Circuits SKY130. analogtobi_2239, core. See docs/blocks.md.
.subckt blk_at_2239 vb1 vdd vin1 vout1 vref1 vss
${prefix}1 n14 n14 vss vss ${nmos} ${width}
${prefix}2 n6 n14 vss vss ${nmos} ${width}
${prefix}3 n12 vref1 n11 vss ${nmos} ${width}
${prefix}4 n9 n13 n11 vss ${nmos} ${width}
${prefix}5 n11 n7 vss vss ${nmos} ${width}
${prefix}6 n14 n9 vdd vdd ${pmos} ${mir}
${prefix}7 n6 n12 vdd vdd ${pmos} ${mir}
${prefix}8 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}9 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}10 n7 n7 vss vss ${nmos} ${width}
${prefix}11 n7 n8 vdd vdd ${pmos} ${mir}
R12 vb1 vss 10k
${prefix}13 n8 n10 vb1 vss ${nmos} ${width}
${prefix}14 n10 vb1 vss vss ${nmos} ${width}
${prefix}15 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}16 n10 n8 vdd vdd ${pmos} ${mir}
${prefix}17 vin1 n6 vout1 vout1 ${nmos} ${width}
R18 n9 vss 10k
R19 n13 vss 10k
R20 vout1 n13 10k
C21 vout1 n9 1p
.ends blk_at_2239
