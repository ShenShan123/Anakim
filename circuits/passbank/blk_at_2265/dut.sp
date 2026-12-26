* Adapted from Analog Circuits SKY130. analogtobi_2265, core. See docs/blocks.md.
.subckt blk_at_2265 vb1 vdd vin1 vout1 vref1 vss
${prefix}1 n14 n14 vss vss ${nmos} ${width}
${prefix}2 n7 n14 vss vss ${nmos} ${width}
${prefix}3 n12 vref1 n11 vss ${nmos} ${width}
${prefix}4 n10 n13 n11 vss ${nmos} ${width}
${prefix}5 n11 n8 vss vss ${nmos} ${width}
${prefix}6 n14 n10 vdd vdd ${pmos} ${mir}
${prefix}7 n7 n12 vdd vdd ${pmos} ${mir}
${prefix}8 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}9 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n8 vss vss ${nmos} ${width}
${prefix}11 n8 n8 vss vss ${nmos} ${width}
${prefix}12 n15 n9 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n8 n15 vdd vdd ${pmos} ${mir}
${prefix}15 n15 n15 vdd vdd ${pmos} ${mir}
R16 n6 vss 10k
R17 vdd n9 10k
${prefix}18 n9 n9 n6 vss ${nmos} ${width}
${prefix}19 vin1 n7 vout1 vout1 ${nmos} ${width}
R20 n10 vss 10k
R21 n13 vss 10k
R22 vout1 n13 10k
C23 vout1 n10 1p
.ends blk_at_2265
