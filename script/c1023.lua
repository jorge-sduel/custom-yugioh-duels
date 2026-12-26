--
local s,id=GetID()
function s.initial_effect(c)

	c:EnableReviveLimit()
	Synchro.AddProcedure(c,aux.FilterBoolFunctionEx(Card.IsType,TYPE_SYNCHRO),2,2,Synchro.NonTuner(Card.IsType,TYPE_SYNCHRO),1,1)
	--spsummon condition
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	c:RegisterEffect(e1)
	--Negate effect/Decrease ATK
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,id)
	--e3:SetTarget(s.target)
	e3:SetOperation(s.operation)
	c:RegisterEffect(e3)
	--summon success
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e4:SetCode(EVENT_SPSUMMON_SUCCESS)
	e4:SetOperation(s.sumsuc)
	c:RegisterEffect(e4)
--
 local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_SINGLE)
	e5:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e5:SetRange(LOCATION_MZONE)
	e5:SetCode(EFFECT_IMMUNE_EFFECT)
	e5:SetValue(s.imfilter)
	e5:SetValue(1)
	c:RegisterEffect(e5)
	--cannot trigger
	local e6=Effect.CreateEffect(c)
		e6:SetType(EFFECT_TYPE_FIELD)
		e6:SetCode(EFFECT_CANNOT_TRIGGER)
		e6:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
		e6:SetRange(LOCATION_MZONE)
		e6:SetTargetRange(0,0xa)
	e6:SetCondition(s.con)
		e6:SetTarget(aux.TargetBoolFunction(Card.IsType,TYPE_TRAP+TYPE_SPELL))
	c:RegisterEffect(e6)
	--
	local e7=Effect.CreateEffect(c)
	e7:SetType(EFFECT_TYPE_SINGLE)
	e7:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e7:SetCode(EFFECT_SET_ATTACK_FINAL)
	e7:SetRange(LOCATION_MZONE)
	e7:SetCondition(s.descon)
	e7:SetValue(4000)
	c:RegisterEffect(e7)
end

function s.sumsuc(e,tp,eg,ep,ev,re,r,rp)
	if e:GetHandler():GetSummonType()~=SUMMON_TYPE_SYNCHRO then return end
	Duel.SetChainLimitTillChainEnd(aux.FALSE)
end
function s.leaveChk(c,category)
	local ex,tg=Duel.GetOperationInfo(0,category)
	return ex and tg~=nil and tg:IsContains(c)
end
function s.imfilter(e,te)
	--function s.efilter(e,te)
	if not te then return false end
	local c=e:GetHandler()
	local ec=te:GetHandler()
	return te:IsHasCategory(CATEGORY_TOHAND+CATEGORY_DESTROY+CATEGORY_REMOVE+CATEGORY_TODECK+CATEGORY_RELEASE+CATEGORY_TOGRAVE+CATEGORY_FUSION_SUMMON) and (ec:IsHasCardTarget(c) or (te:IsHasType(EFFECT_TYPE_ACTIONS) and te:IsHasProperty(EFFECT_FLAG_CARD_TARGET) and c:IsRelateToEffect(te)))
	end
	--[[local c=e:GetOwner()
	return (c:GetDestination()>0 and c:GetReasonEffect()==te)
		or (s.leaveChk(c,CATEGORY_TOHAND) or s.leaveChk(c,CATEGORY_DESTROY) or s.leaveChk(c,CATEGORY_REMOVE)
		or s.leaveChk(c,CATEGORY_TODECK) or s.leaveChk(c,CATEGORY_RELEASE) or s.leaveChk(c,CATEGORY_TOGRAVE))
end]]
function s.con(e)
	return Duel.IsTurnPlayer(e:GetHandlerPlayer())
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	--local ct=1
	--if chk==0 then
		--if e:GetLabel()~=100 then return false end
		--e:SetLabel(0)
		--return 
	--end
	--c:RegisterFlagEffect(id,RESET_CHAIN,0,1,ct)
	local zone=Duel.SelectDisableField(tp,1,LOCATION_MZONE|LOCATION_SZONE,LOCATION_MZONE|LOCATION_SZONE,0)
	--Duel.SelectFieldZone(e:GetHandlerPlayer(),1,0,LOCATION_ONFIELD,0)
	return
	Duel.SetTargetParam(math.log(zone,2)-16)
end
function s.operation(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	--local ct=c:GetFlagEffectLabel(id)
	local zone=Duel.SelectFieldZone(tp,1,0,LOCATION_MZONE,0)
	Duel.SetTargetParam(math.log(zone,2)-16)
	local seq=Duel.GetChainInfo(0,CHAININFO_TARGET_PARAM)
	local tc=Duel.GetFieldCard(1-tp,LOCATION_MZONE,seq)
	if tc then Duel.NegateRelatedChain(tc,RESET_TURN_SET) end
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_DISABLE)
	e1:SetLabel(seq)
	e1:SetTargetRange(0,LOCATION_MZONE)
	e1:SetTarget(s.eftg)
	Duel.RegisterEffect(e1,tp)
	--[[local e2=e1:Clone()
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	e2:SetValue(-ct*500)
	Duel.RegisterEffect(e2,tp)]]
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetProperty(EFFECT_FLAG_CLIENT_HINT)
	e3:SetCode(id)
	e3:SetRange(LOCATION_MZONE)
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_GRANT)
	e4:SetLabel(seq)
	e4:SetTargetRange(0,LOCATION_MZONE)
	e4:SetTarget(s.eftg)
	e4:SetLabelObject(e3)
	Duel.RegisterEffect(e4,tp)
end
function s.eftg(e,c)
	return c:GetSequence()==e:GetLabel()
end
function s.descon(e)
	return e:GetHandler():GetAttack()<1
end
