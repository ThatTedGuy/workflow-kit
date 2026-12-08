// Sample C++ header for the code check tests, in the Unreal style.
#pragma once

UCLASS()
class AMyActor : public AActor
{
	GENERATED_BODY()

public:
	UFUNCTION(BlueprintCallable)
	int32 CountItems(const TArray<int32>& Items) const;
	void Short();
	int32 Inline() const { return Count; }

private:
	int32 Count = 0;
};
