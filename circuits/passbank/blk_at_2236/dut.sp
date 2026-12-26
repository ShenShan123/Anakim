* Adapted from Analog Circuits SKY130. analogtobi_2236, core. See docs/blocks.md.
.subckt blk_at_2236 vb1 vdd vin1 vout1 vref1 vss
${prefix}1 n14 n14 vss vss ${nmos} ${width}
${prefix}2 n7 n14 vss vss ${nmos} ${width}
${prefix}3 n12 vref1 n11 vss ${nmos} ${width}
${prefix}4 n10 n13 n11 vss ${nmos} ${width}
${prefix}5 n11 n8 vss vss ${nmos} ${width}
${prefix}6 n14 n10 vdd vdd ${pmos} ${mir}
${prefix}7 n7 n12 vdd vdd ${pmos} ${mir}
${prefix}8 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}9 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}10 n8 n8 vss vss ${nmos} ${width}
${prefix}11 n8 n9 vdd vdd ${pmos} ${mir}
${prefix}12 n9 vb1 vss vss ${nmos} ${width}
${prefix}13 n6 vb1 vss vss ${nmos} ${width}
${prefix}14 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}15 vb1 n9 vdd vdd ${pmos} ${mir}
R16 vb1 n6 10k
${prefix}17 vin1 n7 vout1 vout1 ${nmos} ${width}
R18 n10 vss 10k
R19 n13 vss 10k
R20 vout1 n13 10k
C21 vout1 n10 1p
.ends blk_at_2236
