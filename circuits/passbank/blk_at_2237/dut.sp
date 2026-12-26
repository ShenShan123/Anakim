* Adapted from Analog Circuits SKY130. analogtobi_2237, core. See docs/blocks.md.
.subckt blk_at_2237 vdd vin1 vout1 vref1 vss
${prefix}1 n12 n12 vss vss ${nmos} ${width}
${prefix}2 n5 n12 vss vss ${nmos} ${width}
${prefix}3 n10 vref1 n9 vss ${nmos} ${width}
${prefix}4 n8 n11 n9 vss ${nmos} ${width}
${prefix}5 n9 n6 vss vss ${nmos} ${width}
${prefix}6 n12 n8 vdd vdd ${pmos} ${mir}
${prefix}7 n5 n10 vdd vdd ${pmos} ${mir}
${prefix}8 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}9 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}10 n6 n6 vss vss ${nmos} ${width}
${prefix}11 n6 n7 vdd vdd ${pmos} ${mir}
R12 n7 vss 10k
${prefix}13 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}14 vin1 n5 vout1 vout1 ${nmos} ${width}
R15 n8 vss 10k
R16 n11 vss 10k
R17 vout1 n11 10k
C18 vout1 n8 1p
.ends blk_at_2237
