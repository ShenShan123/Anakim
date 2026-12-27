* Analog Circuits SKY130, analogtobi_1134. See docs/source-audit.md.
.subckt port_at_1134 vcont1 vdd vout1 vout2 vout3 vout4 vss
${prefix}1 n10 vout3 n7 vss ${nmos} ${width}
${prefix}2 n11 vout4 n7 vss ${nmos} ${mir}
${prefix}3 n9 vout2 n7 vss ${nmos} ${mir}
${prefix}4 n8 vout1 n7 vss ${nmos} ${mir}
${prefix}5 n7 vcont1 vss vss ${nmos} ${mir}
${prefix}6 vout4 vout3 n9 vss ${nmos} ${mir}
${prefix}7 vout1 vout2 n11 vss ${nmos} ${mir}
${prefix}8 vout2 vout1 n10 vss ${nmos} ${mir}
${prefix}9 vout3 vout4 n8 vss ${nmos} ${mir}
L10 vdd wireL10 1u
RL10 wireL10 vout4 1
L11 vout3 wireL11 1u
RL11 wireL11 vdd 1
L12 vout1 wireL12 1u
RL12 wireL12 vdd 1
L13 vdd wireL13 1u
RL13 wireL13 vout2 1
C14 vout4 vss 1p
C15 vout3 vss 1p
C16 vout1 vss 1p
C17 vout2 vss 1p
.ends port_at_1134
