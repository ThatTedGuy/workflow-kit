// Sample C++ file for the code check tests, in the Unreal style.
#include "sample.h"

#define SAMPLE_MACRO(x) \
	do { x; } while (0)

UE_INLINE_GENERATED_CPP_BY_NAME(Sample)

namespace Kit
{
	int32 AMyActor::CountItems(const TArray<int32>& Items) const
	{
		const TCHAR* Text = TEXT("{ not a brace");
		const char Brace = '{';
		auto Add = [&](int32 V) { return V + 1; };
		int32 Total = 0;
		for (int32 Item : Items)
		{
			Total += Add(Item);
		}
		return Total;
	}

	void AMyActor::Short()
	{
		Count = 1;
	}
}
